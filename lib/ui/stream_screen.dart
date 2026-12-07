// SPDX-License-Identifier: AGPL-3.0-only
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sensors_plus/sensors_plus.dart';

import '../core/models.dart';
import '../core/play_settings.dart';
import '../core/remote.dart';
import '../l10n/l10n.dart';
import 'coach_mark.dart';
import '../main.dart';
import 'virtual_pad.dart';

class StreamScreen extends StatefulWidget {
  /// Same Wi-Fi, registered with PIN.
  const StreamScreen({super.key, required String this.host, required RegisteredConsole this.console, required this.accountId})
      : psnConsole = null,
        accessToken = null;

  /// Anywhere, through PSN hole punching.
  const StreamScreen.psn({super.key, required PsnConsole this.psnConsole, required String this.accessToken, required this.accountId})
      : host = null,
        console = null;

  final String? host;
  final RegisteredConsole? console;
  final PsnConsole? psnConsole;
  final String? accessToken;
  final String accountId;

  @override
  State<StreamScreen> createState() => _StreamScreenState();
}

class _StreamScreenState extends State<StreamScreen> {
  /// 비동기 뒤(await 다음)에도 쓸 수 있게 잡아 둔 문구. 언어를 바꾸면 다시 잡힌다.
  late AppLocalizations _l;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l = context.l10n;
  }

  String _fitLabel(VideoFit f) => switch (f) {
        VideoFit.contain => _l.fitContain,
        VideoFit.cover => _l.fitCover,
        VideoFit.fill => _l.fitFill,
      };

  StreamSession? _session;
  StreamSubscription<SessionEvent>? _eventSub;
  StreamSubscription<PadState>? _padSub;
  bool _connected = false;
  bool _showPad = true;
  bool _showMenu = false;
  // Debug builds start muted (silent device tests); release starts with sound.
  bool _muted = kDebugMode;
  String? _status = ''; // '' = 연결 중(문구는 build에서 그 나라 말로), null = 연결됨
  bool _closing = false;
  bool _cantDisplay = false; // 콘솔이 지금 화면은 리모트 플레이 금지라고 알림 → 검은 화면·무음

  // screenshot / recording (Android for now)
  static final bool _canCapture = Platform.isAndroid;
  bool _capturing = false; // guards double taps while a capture call is in flight
  DateTime? _recordingSince;
  Timer? _recordTick;

  PadState _virtual = PadState();
  // 화면 패드를 숨겼을 때 화면을 누르면 터치패드 버튼(손가락 수와 상관없이 하나라도 닿아 있으면 눌림).
  final _touchPointers = <int>{};
  // 화면 제스처: 두 번 탭 = 스크린샷, 1초 길게 = 녹화. 켜져 있으면 한 번 탭은 0.25초 기다렸다 터치패드로 보낸다.
  final _gPointers = <int>{};
  final _menuKey = GlobalKey();
  Timer? _gLong, _gSingle, _tpPulseTimer;
  Offset? _gStart;
  bool _gIgnore = false, _gSecond = false, _gLongFired = false, _gMoved = false, _tpPulse = false;
  PadState _physical = PadState();

  // 설정(이 기기에 저장). 불러오기 전에는 기본값.
  PlaySettings? _ps;
  VideoFit _fit = VideoFit.contain;
  bool _showStats = false;
  PadLayout _padLayout = PadLayout();

  // ① 연결 상태
  Timer? _statsTimer;
  StreamStats? _stats;
  int? _lastFrameCounter;
  DateTime? _lastStatsAt;
  double _fps = 0;

  // ③ 자동 다시 연결
  bool _everConnected = false;
  bool _reconnecting = false;
  int _reconnectAttempt = 0;
  static const _maxReconnect = 3;

  // ⑤ 패드 배치 편집
  bool _editingPad = false;
  PadLayout? _editLayout;
  String? _selectedPart;

  // ⑥ 연사
  Timer? _turboTimer;
  bool _turboOn = true; // 이번 박자에 누른 상태로 보낼지

  // ⑦ 기울여 조준
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  int _rotation = 1; // Surface.ROTATION_90 / _270
  int _gyroX = 0, _gyroY = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    KzVideoChannel.streaming(true);
    _padSub = GamepadChannel.states.listen((s) {
      _physical = s;
      if (_showPad && !_editingPad && mounted) setState(() => _showPad = false); // real pad connected → hide overlay
      _sendPad();
    });
    _loadSettings();
    _start();
  }

  Future<void> _loadSettings() async {
    final ps = await PlaySettings.load();
    if (!mounted) return;
    setState(() {
      _ps = ps;
      _fit = ps.fit;
      _showStats = ps.showStats;
      _padLayout = ps.padLayout;
    });
    _applyStats();
    _applyGyro();
    if (_canCapture) KzVideoChannel.replayEnable(ps.replayBuffer);
  }

  // ------------------------------------------------------------------ ① 연결 상태 표시

  void _applyStats() {
    _statsTimer?.cancel();
    _statsTimer = null;
    _lastFrameCounter = null;
    if (!_showStats) return;
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final st = _connected ? _session?.stats() : null;
      final now = DateTime.now();
      if (st != null && _lastFrameCounter != null && _lastStatsAt != null) {
        final dt = now.difference(_lastStatsAt!).inMilliseconds / 1000;
        final df = st.frameCounter - _lastFrameCounter!;
        if (dt > 0 && df >= 0) _fps = df / dt;
      }
      _lastFrameCounter = st?.frameCounter;
      _lastStatsAt = now;
      if (mounted) setState(() => _stats = st);
    });
  }

  // ------------------------------------------------------------------ ⑦ 기울여 조준

  Future<void> _applyGyro() async {
    await _gyroSub?.cancel();
    _gyroSub = null;
    _gyroX = _gyroY = 0;
    final ps = _ps;
    if (ps == null || !ps.gyroAim) {
      _sendPad();
      return;
    }
    await _refreshRotation();
    _gyroSub = gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval).listen((e) {
      // 가로 화면 기준: 좌우로 돌리기 = 화면 세로축 회전, 위아래로 숙이기 = 화면 가로축 회전.
      final left = _rotation == 1; // ROTATION_90: 폰 윗변이 왼쪽
      final yaw = left ? -e.x : e.x;
      final pitch = left ? e.y : -e.y;
      final sens = _ps?.gyroSensitivity ?? 1;
      final inv = _ps?.gyroInvertY == true ? -1 : 1;
      _gyroX = _gyroAxis(yaw, sens);
      _gyroY = _gyroAxis(pitch, sens) * inv;
      _sendPad();
    });
  }

  /// rad/s → 스틱 값. 미세한 손떨림은 무시하고, 게임 스틱 데드존을 넘도록 작은 움직임도 12%부터 시작.
  static int _gyroAxis(double radPerSec, double sens) {
    const dead = 0.03, full = 2.0, anti = 0.12;
    final a = radPerSec.abs();
    if (a < dead) return 0;
    final v = (((a - dead) * sens) / full).clamp(0.0, 1.0);
    final out = anti + (1 - anti) * v;
    return (radPerSec.sign * out * 32767).round();
  }

  Future<void> _refreshRotation() async {
    try {
      final r = await const MethodChannel('kzplay/system').invokeMethod<int>('rotation');
      if (r != null) _rotation = r;
    } catch (_) {}
  }

  // ------------------------------------------------------------------ ④ 방금 30초 저장

  Future<void> _saveReplay() async {
    if (_capturing || !_connected) return;
    _capturing = true;
    try {
      await KzVideoChannel.replaySave();
      _toast(_l.replaySaving);
    } on PlatformException catch (e) {
      _toast(switch (e.message) {
        'empty' => _l.replayEmpty,
        'busy' => _l.replayBusy,
        'denied' => _l.saveDenied,
        _ => _l.saveFailed,
      });
    } finally {
      _capturing = false;
    }
  }

  // ------------------------------------------------------------------ ③ 자동 다시 연결

  Future<void> _reconnect() async {
    _reconnecting = true;
    _reconnectAttempt++;
    final wasRecording = _recordingSince != null;
    await _stopRecording(showResult: false);
    if (wasRecording) _toast(_l.recordingSavingOnLeave);
    await _eventSub?.cancel();
    _eventSub = null;
    final old = _session;
    if (mounted) {
      setState(() {
        _session = null;
        _connected = false;
        _stats = null;
        _status = context.l10n.reconnecting('$_reconnectAttempt', '$_maxReconnect');
      });
    }
    await old?.dispose();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted || _closing) return;
    _start();
  }

  void _saveLastConsole() {
    final psn = widget.psnConsole;
    final c = widget.console;
    final args = psn != null
        ? {'kind': 'psn', 'id': psn.duid, 'name': psn.name}
        : {'kind': 'lan', 'id': c!.id, 'name': c.nickname};
    const MethodChannel('kzplay/system').invokeMethod('setLastConsole', args).catchError((_) => null);
  }

  Future<void> _start() async {
    try {
      final psn = widget.psnConsole;
      final s = psn != null
          ? await StreamSession.createPsn(
              accessToken: widget.accessToken!,
              console: psn,
              psnAccountId: accountIdBytes(widget.accountId),
            )
          : await StreamSession.create(
              host: widget.host!,
              console: widget.console!,
              psnAccountId: accountIdBytes(widget.accountId),
            );
      if (!mounted) {
        await s.dispose();
        return;
      }
      _eventSub = s.events.listen(_onEvent);
      s.setMuted(_muted);
      setState(() => _session = s);
      if (psn != null) {
        setState(() => _status = context.l10n.connectingPsn);
        await s.connectPsn(psn);
        if (!mounted || _closing) return;
        setState(() => _status = context.l10n.connectingConsole);
      }
      s.start();
    } catch (e) {
      if (_reconnecting && _reconnectAttempt < _maxReconnect && !_closing) {
        _reconnect();
        return;
      }
      final msg = '$e';
      _finish(msg.contains('Host is down') || msg.toLowerCase().contains('timeout')
          ? context.l10n.consoleNoResponse
          : context.l10n.connectFailed(errorText(context.l10n, e)));
    }
  }

  void _onEvent(SessionEvent e) {
    switch (e) {
      case SessionConnected():
        setState(() {
          _connected = true;
          _status = null;
        });
        if (!_everConnected && Platform.isAndroid) _saveLastConsole();
        if (!_everConnected) _streamCoach();
        _everConnected = true;
        if (_reconnecting) _toast(context.l10n.reconnected);
        _reconnecting = false;
        _reconnectAttempt = 0;
        if (_homeWhenConnected) {
          _homeWhenConnected = false;
          Future<void>.delayed(const Duration(seconds: 2), () {
            if (mounted && _cantDisplay) _goHome();
          });
        }
      case SessionLoginPinRequest(:final incorrect):
        _askLoginPin(incorrect);
      case SessionQuit q when !_closing &&
            _everConnected &&
            (_ps?.autoReconnect ?? true) &&
            q.isNetworkDrop &&
            _reconnectAttempt < _maxReconnect:
        _reconnect();
      case SessionQuit(:final isError, :final reason, :final message):
        _finish(isError ? context.l10n.disconnected('$reason${message != null ? ' · $message' : ''}') : null);
      case SessionHolepunch(:final finished):
        if (!finished && !_connected) setState(() => _status = context.l10n.openingVideo);
      case SessionRumble():
        break; // TODO: DualSense / phone vibration
      case SessionCantDisplay(:final value):
        setState(() => _cantDisplay = value);
        // 공식 앱처럼: 접속했는데 영상 앱 등 금지 화면이면 한 번은 자동으로 홈으로 보낸다.
        // (게임 도중 잠깐 막히는 장면에서 매번 홈으로 튕기지 않게 첫 한 번만.)
        if (value && !_autoHomeDone) {
          _autoHomeDone = true;
          if (_connected) {
            _goHome();
          } else {
            _homeWhenConnected = true; // 영상 통로가 열리기 전에 누르면 콘솔에 안 닿는다
          }
        }
    }
  }

  Future<void> _askLoginPin(bool incorrect) async {
    final ctl = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(incorrect ? context.l10n.loginPinWrong : context.l10n.loginPin, style: const TextStyle(fontSize: 18)),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
          style: const TextStyle(fontSize: 22, letterSpacing: 6),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel, style: const TextStyle(fontSize: 15))),
          TextButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: Text(context.l10n.ok, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
    ctl.dispose();
    if (pin == null || pin.isEmpty) {
      _session?.stop();
    } else {
      _session?.setLoginPin(pin);
    }
  }

  /// 앱이 대신 누르고 있는 버튼 (홈 이동용 PS 길게 누르기).
  int _heldByApp = 0;
  bool _autoHomeDone = false;
  bool _homeWhenConnected = false;

  /// PS 버튼을 길게 눌러 콘솔 홈 화면으로 간다 (PS5: 길게=홈, 짧게=제어 센터).
  Future<void> _goHome() async {
    if (_heldByApp != 0) return;
    _heldByApp = PadState.ps;
    _sendPad();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    _heldByApp = 0;
    _sendPad();
    // 콘솔은 홈으로 나가도 '다시 보여줄 수 있음' 신호를 안 보내는 경우가 있다 → 홈 이동 뒤 안내를 닫는다.
    // 아직 막힌 화면이면 콘솔이 다시 금지 신호를 보내 안내가 다시 뜬다.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _cantDisplay = false);
  }

  bool get _gestures => _canCapture && (_ps?.gestureShortcuts ?? true);

  void _gDown(PointerDownEvent e) {
    final first = _gPointers.isEmpty;
    _gPointers.add(e.pointer);
    if (!first) return; // 두 번째 손가락부터는 제스처에 안 쓴다
    if (_showMenu) {
      setState(() => _showMenu = false); // 메뉴가 열려 있으면 닫기만
      _gIgnore = true;
      return;
    }
    _gIgnore = false;
    if (!_gestures) {
      if (!_showPad) {
        _touchPointers.add(e.pointer);
        _sendPad();
      }
      return;
    }
    _gStart = e.position;
    _gMoved = false;
    _gLongFired = false;
    _gSecond = _gSingle?.isActive ?? false;
    _gSingle?.cancel();
    _gSingle = null;
    _gLong?.cancel();
    _gLong = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      _gLongFired = true;
      HapticFeedback.heavyImpact();
      _toggleRecording();
    });
  }

  void _gMove(PointerMoveEvent e) {
    final st = _gStart;
    if (st != null && !_gMoved && (e.position - st).distance > 24) {
      _gMoved = true;
      _gLong?.cancel();
    }
  }

  void _gUp(int pointer, {bool cancel = false}) {
    _releaseTouch(pointer);
    if (!_gPointers.remove(pointer) || _gPointers.isNotEmpty) return;
    if (_gIgnore || !_gestures) return;
    _gLong?.cancel();
    _gStart = null;
    if (cancel || _gLongFired || _gMoved) return;
    if (_gSecond) {
      _gSecond = false;
      HapticFeedback.lightImpact();
      _screenshot();
      return;
    }
    _gSingle = Timer(const Duration(milliseconds: 250), () {
      _gSingle = null;
      if (mounted && !_showPad) _touchpadTap();
    });
  }

  void _touchpadTap() {
    _tpPulse = true;
    _sendPad();
    _tpPulseTimer?.cancel();
    _tpPulseTimer = Timer(const Duration(milliseconds: 80), () {
      _tpPulse = false;
      _sendPad();
    });
  }

  void _streamCoach() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _editingPad) return;
      final l = context.l10n;
      showCoachOnce(context, CoachFlags.stream, [
        CoachStep(target: _menuKey, title: l.coachStreamMenuTitle, body: l.coachStreamMenuBody),
        CoachStep(icon: Icons.touch_app_outlined, title: l.coachStreamTouchTitle, body: l.coachStreamTouchBody),
        if (_canCapture) ...[
          CoachStep(icon: Icons.photo_camera_outlined, title: l.coachStreamTapTitle, body: l.coachStreamTapBody),
          CoachStep(icon: Icons.fiber_manual_record_outlined, title: l.coachStreamHoldTitle, body: l.coachStreamHoldBody),
        ],
      ]);
    });
  }

  void _releaseTouch(int pointer) {
    if (_touchPointers.remove(pointer) && _touchPointers.isEmpty) _sendPad();
  }

  void _sendPad() {
    final s = _session;
    if (s == null) return;
    final v = _virtual, p = _physical;
    final merged = PadState()
      ..buttons = v.buttons | p.buttons | _heldByApp | (_touchPointers.isEmpty && !_tpPulse ? 0 : PadState.touchpad)
      ..l2 = v.l2 > p.l2 ? v.l2 : p.l2
      ..r2 = v.r2 > p.r2 ? v.r2 : p.r2
      ..lx = v.lx != 0 || v.ly != 0 ? v.lx : p.lx
      ..ly = v.lx != 0 || v.ly != 0 ? v.ly : p.ly
      ..rx = v.rx != 0 || v.ry != 0 ? v.rx : p.rx
      ..ry = v.rx != 0 || v.ry != 0 ? v.ry : p.ry;

    // ⑦ 폰 기울기를 오른쪽 스틱에 더한다.
    if (_gyroX != 0 || _gyroY != 0) {
      merged
        ..rx = (merged.rx + _gyroX).clamp(-32767, 32767)
        ..ry = (merged.ry + _gyroY).clamp(-32767, 32767);
    }

    // ⑥ 연사: 고른 버튼을 누르고 있는 동안 초당 10번 눌렀다 뗐다.
    final ps = _ps;
    if (ps != null) {
      final mask = ps.turboMask;
      final heldTurbo = (merged.buttons & mask) != 0 ||
          (ps.turboL2 && merged.l2 > 64) ||
          (ps.turboR2 && merged.r2 > 64);
      if (heldTurbo) {
        _turboTimer ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
          _turboOn = !_turboOn;
          _sendPad();
        });
        if (!_turboOn) {
          merged.buttons &= ~mask;
          if (ps.turboL2) merged.l2 = 0;
          if (ps.turboR2) merged.r2 = 0;
        }
      } else if (_turboTimer != null) {
        _turboTimer!.cancel();
        _turboTimer = null;
        _turboOn = true;
      }
    }
    s.setController(merged);
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text, style: const TextStyle(fontSize: 14)), duration: const Duration(seconds: 2)));
  }

  Future<void> _screenshot() async {
    if (_capturing || !_connected) return;
    _capturing = true;
    try {
      await KzVideoChannel.screenshot();
      _toast(_l.screenshotSaved);
    } on PlatformException catch (e) {
      _toast(e.message == 'denied' ? _l.saveDenied : _l.screenshotFailed);
    } finally {
      _capturing = false;
    }
  }

  Future<void> _toggleRecording() async {
    if (_capturing || !_connected) return;
    _capturing = true;
    try {
      if (_recordingSince == null) {
        await KzVideoChannel.recordStart();
        if (!mounted) return;
        setState(() => _recordingSince = DateTime.now());
        _recordTick = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() {});
        });
      } else {
        await _stopRecording(showResult: true);
      }
    } on PlatformException catch (e) {
      _toast(e.message == 'denied' ? _l.recordDenied : _l.recordStartFailed);
    } finally {
      _capturing = false;
    }
  }

  Future<void> _stopRecording({required bool showResult}) async {
    if (_recordingSince == null) return;
    _recordTick?.cancel();
    _recordTick = null;
    if (mounted) setState(() => _recordingSince = null);
    final secs = await KzVideoChannel.recordStop();
    if (showResult) _toast(secs < 0 ? _l.recordNothing : _l.recordSaving(_clock(secs)));
  }

  static String _clock(int secs) {
    final h = secs ~/ 3600, m = (secs ~/ 60) % 60, s = secs % 60;
    final mm = h > 0 ? m.toString().padLeft(2, '0') : '$m';
    return '${h > 0 ? '$h:' : ''}$mm:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _finish(String? message) async {
    if (_closing) return;
    _closing = true;
    final wasRecording = _recordingSince != null;
    await _stopRecording(showResult: false);
    if (wasRecording) message = message == null ? _l.recordSavingShort : _l.withRecordSaving(message);
    if (mounted) setState(() => _status = context.l10n.quitting);
    await _eventSub?.cancel();
    await _session?.dispose();
    _session = null;
    if (!mounted) return;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message, style: const TextStyle(fontSize: 14))));
    }
    Navigator.of(context).pop();
  }

  Future<void> _confirmQuit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.quitConfirm, style: const TextStyle(fontSize: 18)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.continuePlay, style: const TextStyle(fontSize: 15))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.quit, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
    if (ok == true) {
      _session?.cancelPsn();
      if (_session == null) {
        _finish(null);
      } else {
        _session!.stop(); // SessionQuit follows → _finish
        Future<void>.delayed(const Duration(seconds: 3), () => _finish(null)); // fallback
      }
    }
  }

  @override
  void dispose() {
    _statsTimer?.cancel();
    _turboTimer?.cancel();
    _gLong?.cancel();
    _gSingle?.cancel();
    _tpPulseTimer?.cancel();
    _gyroSub?.cancel();
    if (_canCapture) KzVideoChannel.replayEnable(false);
    _recordTick?.cancel();
    _padSub?.cancel();
    _eventSub?.cancel();
    _session?.dispose();
    KzVideoChannel.streaming(false);
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  // ------------------------------------------------------------------ ② 화면 맞춤

  Widget _video(int textureId) {
    final tex = Texture(textureId: textureId);
    return switch (_fit) {
      VideoFit.contain => Center(child: AspectRatio(aspectRatio: 16 / 9, child: tex)),
      VideoFit.cover => SizedBox.expand(
          child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 1920, height: 1080, child: tex)),
        ),
      VideoFit.fill => SizedBox.expand(child: tex),
    };
  }

  // ------------------------------------------------------------------ ⑤ 패드 배치 편집

  void _startPadEdit() {
    setState(() {
      _editingPad = true;
      _editLayout = _padLayout.copy();
      _selectedPart = null;
      _virtual = PadState();
    });
    _sendPad();
  }

  void _endPadEdit({required bool save}) {
    setState(() {
      if (save && _editLayout != null) {
        _padLayout = _editLayout!;
        _ps?.padLayout = _padLayout;
      }
      _editingPad = false;
      _editLayout = null;
      _selectedPart = null;
      _showPad = true;
    });
    if (save) _toast(context.l10n.padLayoutSaved);
  }

  Widget _padEditorBar() {
    final l = _editLayout!;
    final sel = _selectedPart;
    final t = sel == null ? null : l.of(sel);
    Widget small(String label, VoidCallback? onTap) => TextButton(
          onPressed: onTap,
          child: Text(label, style: TextStyle(fontSize: 14, color: onTap == null ? Colors.white38 : Colors.white)),
        );
    return Positioned(
      top: 6,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: KzColors.surface.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(sel == null ? context.l10n.padEditHint : VirtualPad.name(context, sel),
                style: const TextStyle(fontSize: 14, color: Colors.white)),
            const SizedBox(width: 6),
            small(context.l10n.padSmaller, t == null ? null : () => setState(() => t.scale = (t.scale - 0.1).clamp(0.6, 2.0))),
            small(context.l10n.padBigger, t == null ? null : () => setState(() => t.scale = (t.scale + 0.1).clamp(0.6, 2.0))),
            const SizedBox(width: 4),
            Text(context.l10n.padOpacity, style: const TextStyle(fontSize: 14, color: Colors.white70)),
            SizedBox(
              width: 110,
              child: Slider(
                value: l.opacity.clamp(0.2, 1.0),
                min: 0.2,
                max: 1.0,
                onChanged: (v) => setState(() => l.opacity = v),
              ),
            ),
            small(context.l10n.padReset, () => setState(() {
                  _editLayout = PadLayout();
                  _selectedPart = null;
                })),
            small(context.l10n.cancel, () => _endPadEdit(save: false)),
            FilledButton(
              onPressed: () => _endPadEdit(save: true),
              child: Text(context.l10n.save, style: const TextStyle(fontSize: 14)),
            ),
          ]),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ 설정 패널

  static const _turboButtons = [
    ('✕', PadState.cross), ('○', PadState.circle), ('□', PadState.square), ('△', PadState.triangle),
    ('L1', PadState.l1), ('R1', PadState.r1),
  ];

  Future<void> _openSettings() async {
    final ps = _ps;
    if (ps == null) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.close,
      barrierColor: Colors.black38,
      pageBuilder: (ctx, _, _) => Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: KzColors.surface,
          child: SafeArea(
            left: false,
            child: SizedBox(
              width: 360,
              height: double.infinity,
              child: StatefulBuilder(builder: (ctx, setLocal) {
                void set(VoidCallback f) {
                  f();
                  setLocal(() {});
                  if (mounted) setState(() {});
                }
                const title = TextStyle(fontSize: 15, color: KzColors.text);
                const sub = TextStyle(fontSize: 14, color: KzColors.sub);
                Widget header(String t) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                      child: Text(t, style: const TextStyle(fontSize: 14, color: KzColors.accent, fontWeight: FontWeight.w700)),
                    );
                return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 4, 0),
                    child: Row(children: [
                      Expanded(child: Text(context.l10n.settings, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KzColors.text))),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: KzColors.sub)),
                    ]),
                  ),
                  header(context.l10n.sectionScreen),
                  SwitchListTile(
                    title: Text(context.l10n.showStats, style: title),
                    subtitle: Text(context.l10n.showStatsSub, style: sub),
                    value: _showStats,
                    onChanged: (v) => set(() {
                      _showStats = v;
                      ps.showStats = v;
                      _applyStats();
                    }),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: Row(children: [
                      Expanded(child: Text(context.l10n.videoFit, style: title)),
                      SegmentedButton<VideoFit>(
                        showSelectedIcon: false,
                        segments: [
                          for (final f in VideoFit.values)
                            ButtonSegment(value: f, label: Text(_fitLabel(f), style: const TextStyle(fontSize: 14))),
                        ],
                        selected: {_fit},
                        onSelectionChanged: (v) => set(() {
                          _fit = v.first;
                          ps.fit = _fit;
                        }),
                      ),
                    ]),
                  ),
                  header(context.l10n.sectionConnection),
                  SwitchListTile(
                    title: Text(context.l10n.autoReconnect, style: title),
                    subtitle: Text(context.l10n.autoReconnectSub, style: sub),
                    value: ps.autoReconnect,
                    onChanged: (v) => set(() => ps.autoReconnect = v),
                  ),
                  if (_canCapture) ...[
                    header(context.l10n.sectionSave),
                    SwitchListTile(
                      title: Text(context.l10n.replayBuffer, style: title),
                      subtitle: Text(context.l10n.replayBufferSub, style: sub),
                      value: ps.replayBuffer,
                      onChanged: (v) => set(() {
                        ps.replayBuffer = v;
                        KzVideoChannel.replayEnable(v);
                      }),
                    ),
                    SwitchListTile(
                      title: Text(context.l10n.gestureShortcuts, style: title),
                      subtitle: Text(context.l10n.gestureShortcutsSub, style: sub),
                      value: ps.gestureShortcuts,
                      onChanged: (v) => set(() => ps.gestureShortcuts = v),
                    ),
                  ],
                  header(context.l10n.sectionControls),
                  ListTile(
                    title: Text(context.l10n.padEdit, style: title),
                    subtitle: Text(context.l10n.padEditSub, style: sub),
                    trailing: const Icon(Icons.chevron_right, color: KzColors.sub),
                    onTap: () {
                      Navigator.pop(ctx);
                      _startPadEdit();
                    },
                  ),
                  SwitchListTile(
                    title: Text(context.l10n.gyroAim, style: title),
                    subtitle: Text(context.l10n.gyroAimSub, style: sub),
                    value: ps.gyroAim,
                    onChanged: (v) => set(() {
                      ps.gyroAim = v;
                      _applyGyro();
                    }),
                  ),
                  if (ps.gyroAim) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(children: [
                        Text(context.l10n.sensitivity, style: sub),
                        Expanded(
                          child: Slider(
                            value: ps.gyroSensitivity,
                            min: 0.5,
                            max: 2.0,
                            divisions: 15,
                            label: ps.gyroSensitivity.toStringAsFixed(1),
                            onChanged: (v) => set(() => ps.gyroSensitivity = v),
                          ),
                        ),
                      ]),
                    ),
                    SwitchListTile(
                      title: Text(context.l10n.invertY, style: title),
                      value: ps.gyroInvertY,
                      onChanged: (v) => set(() => ps.gyroInvertY = v),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(context.l10n.turbo, style: title),
                      const SizedBox(height: 2),
                      Text(context.l10n.turboSub, style: sub),
                      const SizedBox(height: 8),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        for (final (label, bit) in _turboButtons)
                          FilterChip(
                            label: Text(label, style: const TextStyle(fontSize: 14)),
                            selected: ps.turboMask & bit != 0,
                            onSelected: (on) => set(() => ps.turboMask = on ? ps.turboMask | bit : ps.turboMask & ~bit),
                          ),
                        FilterChip(
                          label: const Text('L2', style: TextStyle(fontSize: 14)),
                          selected: ps.turboL2,
                          onSelected: (on) => set(() => ps.turboL2 = on),
                        ),
                        FilterChip(
                          label: const Text('R2', style: TextStyle(fontSize: 14)),
                          selected: ps.turboR2,
                          onSelected: (on) => set(() => ps.turboR2 = on),
                        ),
                      ]),
                    ]),
                  ),
                  if (Platform.isAndroid)
                    ListTile(
                      title: Text(context.l10n.swapAB, style: title),
                      subtitle: Text(context.l10n.swapABSub, style: sub),
                      onTap: () async {
                        final swapped = await const MethodChannel('kzplay/system').invokeMethod<bool>('toggleSwapFace');
                        _toast(swapped == true ? _l.swapOnToast : _l.swapOffToast);
                      },
                    ),
                ]);
              }),
            ),
          ),
        ),
      ),
    );
  }

  bool get _touchLayer => _connected && !_editingPad && !_cantDisplay && _status == null;

  @override
  Widget build(BuildContext context) {
    final s = _session;
    // 누른 채로 터치 층이 사라지면(패드 보이기 등) 손을 뗀 신호가 안 오니 여기서 뗀다.
    if (!_touchLayer && _touchPointers.isNotEmpty) {
      _touchPointers.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) => _sendPad());
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (s != null) _video(s.textureId),
            if (_touchLayer)
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _gDown,
                  onPointerMove: _gMove,
                  onPointerUp: (e) => _gUp(e.pointer),
                  onPointerCancel: (e) => _gUp(e.pointer, cancel: true),
                ),
              ),
            if ((_showPad && _connected) || _editingPad)
              VirtualPad(
                layout: _editingPad ? _editLayout! : _padLayout,
                editing: _editingPad,
                selected: _selectedPart,
                onSelect: (id) => setState(() => _selectedPart = id),
                onLayoutChanged: () => setState(() {}),
                onChanged: (v) {
                  _virtual = v;
                  _sendPad();
                },
              ),
            if (_showStats && _connected && !_editingPad)
              Positioned(
                top: 8,
                right: 12,
                child: IgnorePointer(child: _StatsBadge(stats: _stats, fps: _fps)),
              ),
            if (_cantDisplay && _status == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.block, size: 40, color: Colors.white70),
                    const SizedBox(height: 12),
                    Text(context.l10n.cantDisplayTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text(context.l10n.cantDisplayBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.5)),
                    const SizedBox(height: 16),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      FilledButton.icon(
                        onPressed: _heldByApp != 0 ? null : _goHome,
                        icon: const Icon(Icons.home_outlined),
                        label: Text(context.l10n.goConsoleHome, style: const TextStyle(fontSize: 15)),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => setState(() => _cantDisplay = false),
                        child: Text(context.l10n.close, style: const TextStyle(fontSize: 15, color: Colors.white70)),
                      ),
                    ]),
                  ]),
                ),
              ),
            if (_status != null)
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 14),
                  Text(_status!.isEmpty ? context.l10n.streamConnecting : _status!, style: const TextStyle(fontSize: 15, color: Colors.white70)),
                ]),
              ),
            if (_recordingSince != null)
              Positioned(
                top: 8,
                left: 12,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.circle, color: Color(0xFFE53935), size: 12),
                      const SizedBox(width: 6),
                      Text(context.l10n.recordingClock(_clock(DateTime.now().difference(_recordingSince!).inSeconds)),
                          style: const TextStyle(fontSize: 14, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()])),
                    ]),
                  ),
                ),
              ),
            if (_editingPad) _padEditorBar(),
            // small menu handle at top-center
            if (!_editingPad)
            Positioned(
              top: 6,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  key: _menuKey,
                  onTap: () => setState(() => _showMenu = !_showMenu),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.expand_more, color: Colors.white70, size: 20),
                  ),
                ),
              ),
            ),
            if (_showMenu && !_editingPad)
              Positioned(
                top: 44,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: KzColors.surface.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(12)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _MenuButton(
                        icon: _showPad ? Icons.gamepad : Icons.gamepad_outlined,
                        label: _showPad ? context.l10n.hidePad : context.l10n.showPad,
                        onTap: () => setState(() => _showPad = !_showPad),
                      ),
                      _MenuButton(
                        icon: _muted ? Icons.volume_off : Icons.volume_up,
                        label: _muted ? context.l10n.unmute : context.l10n.mute,
                        onTap: () {
                          setState(() => _muted = !_muted);
                          _session?.setMuted(_muted);
                        },
                      ),
                      if (_canCapture && _connected) ...[
                        _MenuButton(icon: Icons.photo_camera_outlined, label: context.l10n.screenshot, onTap: () {
                          setState(() => _showMenu = false);
                          _screenshot();
                        }),
                        _MenuButton(
                          icon: _recordingSince != null ? Icons.stop_circle_outlined : Icons.fiber_manual_record,
                          iconColor: _recordingSince != null ? null : const Color(0xFFE53935),
                          label: _recordingSince != null ? context.l10n.stopRecording : context.l10n.record,
                          onTap: () {
                            setState(() => _showMenu = false);
                            _toggleRecording();
                          },
                        ),
                        if (_ps?.replayBuffer ?? true)
                          _MenuButton(icon: Icons.history, label: context.l10n.replay30, onTap: () {
                            setState(() => _showMenu = false);
                            _saveReplay();
                          }),
                      ],
                      _MenuButton(icon: Icons.tune, label: context.l10n.settings, onTap: () {
                        setState(() => _showMenu = false);
                        _openSettings();
                      }),
                      _MenuButton(icon: Icons.close, label: context.l10n.quit, onTap: _confirmQuit),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.icon, required this.label, required this.onTap, this.iconColor});
  final IconData icon;
  final Color? iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: iconColor ?? Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.white)),
          ]),
        ),
      );
}

class _StatsBadge extends StatelessWidget {
  const _StatsBadge({required this.stats, required this.fps});
  final StreamStats? stats;
  final double fps;

  @override
  Widget build(BuildContext context) {
    final st = stats;
    final text = st == null
        ? context.l10n.statsChecking
        : context.l10n.stats('${st.rttMs.round()}', '${fps.round()}', st.mbps.toStringAsFixed(1), (st.packetLoss * 100).toStringAsFixed(1));
    final bad = st != null && (st.packetLoss > 0.03 || (fps > 0 && fps < 40) || st.rttMs > 80);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
      child: Text(text,
          style: TextStyle(
            fontSize: 14,
            color: bad ? const Color(0xFFFFB74D) : Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
          )),
    );
  }
}
