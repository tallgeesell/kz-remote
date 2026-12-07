// SPDX-License-Identifier: AGPL-3.0-only
// Dart-side wrappers for discovery, registration and streaming sessions.
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';

import '../native/kz_native.dart';
import 'models.dart';

// ------------------------------------------------------------------ discovery

class Discovery {
  Discovery() {
    _callable = NativeCallable<KzJsonCbNative>.listener(_onJson);
  }

  late final NativeCallable<KzJsonCbNative> _callable;
  final _controller = StreamController<List<DiscoveredHost>>.broadcast();
  Pointer<Void> _handle = nullptr;

  Stream<List<DiscoveredHost>> get hosts => _controller.stream;

  void _onJson(int tag, Pointer<Utf8> json) {
    final j = KzNative.instance.takeJson(json);
    final list = (j['hosts'] as List<dynamic>).map((e) => DiscoveredHost.fromJson(e as Map<String, dynamic>)).toList();
    if (!_controller.isClosed) _controller.add(list);
  }

  void start() {
    if (_handle != nullptr) return;
    final n = KzNative.instance;
    final err = calloc<Int32>();
    try {
      _handle = n.discoveryStart(_callable.nativeFunction, 0, err);
      n.check(err.value);
    } finally {
      calloc.free(err);
    }
  }

  void stop() {
    if (_handle == nullptr) return;
    KzNative.instance.discoveryStop(_handle);
    _handle = nullptr;
  }

  void dispose() {
    stop();
    _callable.close();
    _controller.close();
  }
}

int wakeupConsole(String host, RegisteredConsole c) {
  final n = KzNative.instance;
  final h = host.toNativeUtf8();
  final key = kzBytes(hexToBytes(c.registKey));
  try {
    return n.wakeup(h, key, c.isPs5);
  } finally {
    calloc.free(h);
    calloc.free(key);
  }
}

// ------------------------------------------------------------------ PSN consoles

/// PS5 + PS4 consoles linked to the account. Blocking network work runs off the UI isolate.
Future<List<PsnConsole>> listPsnConsoles(String accessToken) async {
  final jsons = await Isolate.run(() {
    final n = KzNative.instance;
    final out = <String>[];
    // chiaki-ng's PSN device list supports PS5 only.
    for (final ps5 in [true]) {
      final t = accessToken.toNativeUtf8();
      final err = calloc<Int32>();
      try {
        final p = n.psnListDevices(t, ps5, err);
        if (p != nullptr) {
          out.add(p.toDartString());
          n.free(p.cast());
        } else if (ps5) {
          // PS5 list failing usually means the token is bad; PS4 list may legitimately be empty/unsupported.
          throw KzException(err.value, n.errorString(err.value));
        }
      } finally {
        calloc.free(t);
        calloc.free(err);
      }
    }
    return out;
  });
  final consoles = <PsnConsole>[];
  for (final j in jsons) {
    final m = jsonDecode(j) as Map<String, dynamic>;
    consoles.addAll((m['devices'] as List<dynamic>).map((e) => PsnConsole.fromJson(e as Map<String, dynamic>)));
  }
  return consoles;
}

// ------------------------------------------------------------------ registration

class RegistFailed implements Exception {
  RegistFailed({required this.noResponse});
  /// true = 콘솔이 응답하지 않음, false = PIN·PSN 계정이 맞지 않음.
  final bool noResponse;
}

/// Registers with the console using the 8-digit PIN shown on
/// 설정 > 시스템 > 리모트 플레이 > 기기 연결.
Future<RegisteredConsole> registerConsole({
  required DiscoveredHost host,
  required Uint8List psnAccountId,
  required int pin,
}) async {
  final n = KzNative.instance;
  final done = Completer<Map<String, dynamic>>();
  final callable = NativeCallable<KzJsonCbNative>.listener((int tag, Pointer<Utf8> json) {
    final j = n.takeJson(json);
    if (!done.isCompleted) done.complete(j);
  });
  final h = host.addr.toNativeUtf8();
  final acc = kzBytes(psnAccountId);
  final err = calloc<Int32>();
  Pointer<Void> regist = nullptr;
  try {
    regist = n.registStart(host.registTarget, h, false, acc, pin, 0, callable.nativeFunction, 0, err);
    n.check(err.value);
    final j = await done.future.timeout(const Duration(seconds: 30), onTimeout: () {
      n.registStop(regist);
      return {'type': 'timeout'};
    });
    switch (j['type']) {
      case 'success':
        return RegisteredConsole(
          id: host.id.isNotEmpty ? host.id : (j['mac'] as String),
          nickname: (j['nickname'] as String?)?.isNotEmpty == true ? j['nickname'] as String : host.name,
          target: j['target'] as int,
          registKey: j['regist_key'] as String,
          rpKey: j['rp_key'] as String,
          lastAddr: host.addr,
        );
      case 'timeout':
        throw RegistFailed(noResponse: true);
      default:
        throw RegistFailed(noResponse: false);
    }
  } finally {
    if (regist != nullptr) n.registFree(regist);
    calloc.free(h);
    calloc.free(acc);
    calloc.free(err);
    callable.close();
  }
}

// ------------------------------------------------------------------ video texture (platform side)

class KzVideoChannel {
  static const _ch = MethodChannel('kzplay/video');

  static Future<int> create(int width, int height) async =>
      (await _ch.invokeMethod<int>('create', {'width': width, 'height': height}))!;
  static Future<void> attach(int sessionAddress) => _ch.invokeMethod('attach', {'session': sessionAddress});
  static Future<void> detach() => _ch.invokeMethod('detach');
  static Future<void> release() => _ch.invokeMethod('release');
  static Future<void> streaming(bool on) => _ch.invokeMethod('streaming', {'on': on});

  /// Saves the current game picture to the gallery. Throws PlatformException on failure.
  static Future<void> screenshot() => _ch.invokeMethod('screenshot');

  /// Starts recording the stream (as sent by the console, no re-encode) to the gallery.
  static Future<void> recordStart() => _ch.invokeMethod('recordStart');

  /// Finishes the recording. Returns its length in seconds, or -1 if nothing was saved.
  static Future<int> recordStop() async => (await _ch.invokeMethod<int>('recordStop')) ?? -1;

  /// "방금 30초 저장" 버퍼 켜기/끄기 (Android).
  static Future<void> replayEnable(bool on) => _ch.invokeMethod('replayEnable', {'on': on});

  /// 버퍼에 담긴 마지막 30초를 사진첩에 저장(워터마크 처리 후 알림). 버퍼가 비었으면 PlatformException('empty').
  static Future<void> replaySave() => _ch.invokeMethod('replaySave');
}

// ------------------------------------------------------------------ controller state

class PadState {
  int buttons = 0;
  int l2 = 0;
  int r2 = 0;
  int lx = 0, ly = 0, rx = 0, ry = 0;

  static const cross = 1 << 0, circle = 1 << 1, square = 1 << 2, triangle = 1 << 3;
  static const left = 1 << 4, right = 1 << 5, up = 1 << 6, down = 1 << 7;
  static const l1 = 1 << 8, r1 = 1 << 9, l3 = 1 << 10, r3 = 1 << 11;
  static const options = 1 << 12, share = 1 << 13, touchpad = 1 << 14, ps = 1 << 15;
}

class GamepadChannel {
  static const _ch = EventChannel('kzplay/gamepad');

  /// Full event maps incl. "raw" (Android key name), "device" and "swap" — for the tester.
  static Stream<Map<String, dynamic>> get rawEvents =>
      _ch.receiveBroadcastStream().map((e) => (e as Map).cast<String, dynamic>());
  static Stream<PadState> get states => _ch.receiveBroadcastStream().map((e) {
        final m = (e as Map).cast<String, dynamic>();
        return PadState()
          ..buttons = m['buttons'] as int
          ..l2 = m['l2'] as int
          ..r2 = m['r2'] as int
          ..lx = m['lx'] as int
          ..ly = m['ly'] as int
          ..rx = m['rx'] as int
          ..ry = m['ry'] as int;
      });
}

// ------------------------------------------------------------------ streaming session

sealed class SessionEvent {}

class SessionConnected extends SessionEvent {}

class SessionLoginPinRequest extends SessionEvent {
  SessionLoginPinRequest(this.incorrect);
  final bool incorrect;
}

class SessionQuit extends SessionEvent {
  SessionQuit({required this.isError, required this.reason, this.reasonCode = 0, this.message});
  final bool isError;
  final String reason;
  final int reasonCode; // ChiakiQuitReason
  final String? message;

  /// 네트워크가 잠깐 끊긴 경우(다시 연결해 볼 만함). 로그인 실패·다른 기기 사용 중 등은 제외.
  bool get isNetworkDrop => isError && const {7, 8, 10, 11}.contains(reasonCode);
}

/// 연결 상태 숫자.
class StreamStats {
  StreamStats(this.rttMs, this.mbps, this.packetLoss, this.frameCounter);
  final double rttMs, mbps, packetLoss;
  final int frameCounter;
}

class SessionHolepunch extends SessionEvent {
  SessionHolepunch(this.finished);
  final bool finished;
}

class SessionRumble extends SessionEvent {
  SessionRumble(this.left, this.right);
  final int left, right;
}

/// 콘솔이 지금 화면은 리모트 플레이로 보낼 수 없다고 알림 (영상 앱·일부 게임 장면). false = 다시 보낼 수 있음.
class SessionCantDisplay extends SessionEvent {
  SessionCantDisplay(this.value);
  final bool value;
}

class StreamSession {
  StreamSession._(this._handle, this._callable, this._events, this.textureId);

  final Pointer<Void> _handle;
  final NativeCallable<KzJsonCbNative> _callable;
  final StreamController<SessionEvent> _events;
  final int textureId;
  bool _disposed = false;
  bool _started = false; // chiaki_session_join is only valid after a successful start

  Stream<SessionEvent> get events => _events.stream;

  /// PS5: 1080p HEVC. PS4: asks for 1080p and the lib steps down to 720p
  /// automatically on a non-Pro PS4 (Pro keeps 1080p).
  static (StreamController<SessionEvent>, NativeCallable<KzJsonCbNative>) _eventPipe() {
    final n = KzNative.instance;
    final events = StreamController<SessionEvent>.broadcast();
    final callable = NativeCallable<KzJsonCbNative>.listener((int tag, Pointer<Utf8> json) {
      final j = n.takeJson(json);
      final ev = switch (j['type']) {
        'connected' => SessionConnected(),
        'login_pin_request' => SessionLoginPinRequest(j['incorrect'] == true),
        'quit' => SessionQuit(
            isError: j['is_error'] == true,
            reason: j['reason_str'] as String? ?? '',
            reasonCode: j['reason'] as int? ?? 0,
            message: j['message'] as String?,
          ),
        'rumble' => SessionRumble(j['left'] as int, j['right'] as int),
        'holepunch' => SessionHolepunch(j['finished'] == true),
        'cantdisplay' => SessionCantDisplay(j['value'] == true),
        _ => null,
      };
      if (ev != null && !events.isClosed) events.add(ev);
    });
    return (events, callable);
  }

  static const _resolution1080p = 4;
  static const _codecH264 = 0, _codecH265 = 1;

  static Future<StreamSession> create({
    required String host,
    required RegisteredConsole console,
    required Uint8List psnAccountId,
  }) async {
    final n = KzNative.instance;
    final (events, callable) = _eventPipe();
    const resolution1080p = _resolution1080p;
    const codecH264 = _codecH264, codecH265 = _codecH265;
    final h = host.toNativeUtf8();
    final key = kzBytes(hexToBytes(console.registKey));
    final rp = kzBytes(hexToBytes(console.rpKey));
    final acc = kzBytes(psnAccountId);
    final err = calloc<Int32>();
    try {
      final handle = n.sessionCreate(h, console.isPs5, key, rp, acc, resolution1080p, 60,
          console.isPs5 ? codecH265 : codecH264, callable.nativeFunction, 0, err);
      if (err.value != 0 || handle == nullptr) {
        callable.close();
        events.close();
        throw KzException(err.value, n.errorString(err.value));
      }
      final texture = await KzVideoChannel.create(1920, 1080);
      await KzVideoChannel.attach(handle.address);
      return StreamSession._(handle, callable, events, texture);
    } finally {
      calloc.free(h);
      calloc.free(key);
      calloc.free(rp);
      calloc.free(acc);
      calloc.free(err);
    }
  }

  /// Internet session through PSN (no LAN, no PIN). Call [connectPsn] next, then [start].
  static Future<StreamSession> createPsn({
    required String accessToken,
    required PsnConsole console,
    required Uint8List psnAccountId,
  }) async {
    final n = KzNative.instance;
    final (events, callable) = _eventPipe();
    final t = accessToken.toNativeUtf8();
    final acc = kzBytes(psnAccountId);
    final err = calloc<Int32>();
    try {
      final handle = n.sessionCreatePsn(t, console.isPs5, acc, _resolution1080p, 60,
          console.isPs5 ? _codecH265 : _codecH264, callable.nativeFunction, 0, err);
      if (err.value != 0 || handle == nullptr) {
        callable.close();
        events.close();
        throw KzException(err.value, n.errorString(err.value));
      }
      final texture = await KzVideoChannel.create(1920, 1080);
      await KzVideoChannel.attach(handle.address);
      return StreamSession._(handle, callable, events, texture);
    } finally {
      calloc.free(t);
      calloc.free(acc);
      calloc.free(err);
    }
  }

  /// Blocking PSN signalling + control hole punch, run off the UI isolate.
  Future<void> connectPsn(PsnConsole console) async {
    final address = _handle.address;
    final duid = console.duid;
    final ps5 = console.isPs5;
    final err = await Isolate.run(() {
      final d = duid.toNativeUtf8();
      try {
        return KzNative.instance.sessionPsnConnect(Pointer<Void>.fromAddress(address), d, ps5);
      } finally {
        calloc.free(d);
      }
    });
    KzNative.instance.check(err);
  }

  void cancelPsn() {
    if (!_disposed) KzNative.instance.sessionPsnCancel(_handle);
  }

  void start() {
    KzNative.instance.check(KzNative.instance.sessionStart(_handle));
    _started = true;
  }

  void setController(PadState s) {
    if (_disposed) return;
    KzNative.instance.sessionSetController(_handle, s.buttons, s.l2, s.r2, s.lx, s.ly, s.rx, s.ry);
  }

  void setLoginPin(String pin) {
    final p = pin.toNativeUtf8();
    try {
      KzNative.instance.sessionSetLoginPin(_handle, p);
    } finally {
      calloc.free(p);
    }
  }

  void setMuted(bool muted) => KzNative.instance.sessionSetMuted(_handle, muted);

  /// null = 이 기기 네이티브 빌드에 아직 없음.
  StreamStats? stats() {
    final f = KzNative.instance.sessionGetStats;
    if (f == null || _disposed) return null;
    final out = calloc<Double>(4);
    try {
      f(_handle, out);
      return StreamStats(out[0], out[1], out[2], out[3].toInt());
    } finally {
      calloc.free(out);
    }
  }

  /// Asks the session to end; a [SessionQuit] event follows.
  void stop() {
    if (!_disposed && _started) KzNative.instance.sessionStop(_handle);
  }

  /// Call after [SessionQuit] (or after [stop]). Tears down decoder, joins the
  /// session thread off the UI isolate and frees everything.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_started) KzNative.instance.sessionStop(_handle);
    await KzVideoChannel.detach();
    if (_started) {
      final address = _handle.address;
      await Isolate.run(() => KzNative.instance.sessionJoin(Pointer<Void>.fromAddress(address)));
    }
    await KzVideoChannel.release();
    KzNative.instance.sessionFree(_handle);
    _callable.close();
    await _events.close();
  }
}

/// PSN account id ("user_id" as 8-byte little-endian, base64) → raw bytes.
Uint8List accountIdBytes(String base64Id) => base64Decode(base64Id);
