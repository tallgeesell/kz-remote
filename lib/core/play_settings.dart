// SPDX-License-Identifier: AGPL-3.0-only
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 화면 맞춤 방식.
enum VideoFit {
  contain, // 맞춤: 16:9 그대로, 남는 곳은 검은 띠
  cover, // 채우기: 비율 유지하고 꽉 채움(가장자리 조금 잘림)
  fill, // 늘리기: 화면에 맞춰 늘림(비율 바뀜)
}

/// 화면 패드 한 요소의 위치·크기 조정값. 위치는 화면 크기에 대한 비율(0.1 = 화면의 10%).
class PadItemTweak {
  PadItemTweak({this.dx = 0, this.dy = 0, this.scale = 1});
  double dx, dy, scale;

  Map<String, dynamic> toJson() => {'dx': dx, 'dy': dy, 's': scale};
  factory PadItemTweak.fromJson(Map<String, dynamic> j) => PadItemTweak(
        dx: (j['dx'] as num?)?.toDouble() ?? 0,
        dy: (j['dy'] as num?)?.toDouble() ?? 0,
        scale: (j['s'] as num?)?.toDouble() ?? 1,
      );
}

/// 화면 패드 배치(요소별 조정 + 전체 투명도).
class PadLayout {
  PadLayout({Map<String, PadItemTweak>? items, this.opacity = 1})
      : items = items ?? {};
  final Map<String, PadItemTweak> items;
  double opacity; // 0.2 ~ 1

  PadItemTweak of(String id) => items.putIfAbsent(id, PadItemTweak.new);

  PadLayout copy() => PadLayout(
        items: {for (final e in items.entries) e.key: PadItemTweak.fromJson(e.value.toJson())},
        opacity: opacity,
      );

  String encode() => jsonEncode({'o': opacity, 'i': items.map((k, v) => MapEntry(k, v.toJson()))});

  static PadLayout decode(String? raw) {
    if (raw == null || raw.isEmpty) return PadLayout();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final items = (j['i'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, PadItemTweak.fromJson(v as Map<String, dynamic>)));
      return PadLayout(items: items, opacity: (j['o'] as num?)?.toDouble() ?? 1);
    } catch (_) {
      return PadLayout();
    }
  }
}

/// 리모트 플레이 화면 설정(이 기기에만 저장).
class PlaySettings {
  PlaySettings._(this._p);
  final SharedPreferences _p;

  static PlaySettings? _instance;
  static Future<PlaySettings> load() async => _instance ??= PlaySettings._(await SharedPreferences.getInstance());

  bool get showStats => _p.getBool('ps_stats') ?? false;
  set showStats(bool v) => _p.setBool('ps_stats', v);

  VideoFit get fit => VideoFit.values.firstWhere((e) => e.name == _p.getString('ps_fit'), orElse: () => VideoFit.contain);
  set fit(VideoFit v) => _p.setString('ps_fit', v.name);

  bool get autoReconnect => _p.getBool('ps_reconnect') ?? true;
  set autoReconnect(bool v) => _p.setBool('ps_reconnect', v);

  bool get replayBuffer => _p.getBool('ps_replay') ?? true;
  set replayBuffer(bool v) => _p.setBool('ps_replay', v);

  /// 화면 빈 곳 두 번 탭 = 스크린샷, 1초 길게 = 녹화 시작·끝.
  bool get gestureShortcuts => _p.getBool('ps_gestures') ?? true;
  set gestureShortcuts(bool v) => _p.setBool('ps_gestures', v);

  bool get gyroAim => _p.getBool('ps_gyro') ?? false;
  set gyroAim(bool v) => _p.setBool('ps_gyro', v);

  /// 기울여 조준 감도 0.5 ~ 2.0.
  double get gyroSensitivity => _p.getDouble('ps_gyro_sens') ?? 1.0;
  set gyroSensitivity(double v) => _p.setDouble('ps_gyro_sens', v);

  bool get gyroInvertY => _p.getBool('ps_gyro_inv') ?? false;
  set gyroInvertY(bool v) => _p.setBool('ps_gyro_inv', v);

  /// 연사로 보낼 버튼(PadState 비트, L2/R2는 [turboL2]/[turboR2]).
  int get turboMask => _p.getInt('ps_turbo') ?? 0;
  set turboMask(int v) => _p.setInt('ps_turbo', v);
  bool get turboL2 => _p.getBool('ps_turbo_l2') ?? false;
  set turboL2(bool v) => _p.setBool('ps_turbo_l2', v);
  bool get turboR2 => _p.getBool('ps_turbo_r2') ?? false;
  set turboR2(bool v) => _p.setBool('ps_turbo_r2', v);

  PadLayout get padLayout => PadLayout.decode(_p.getString('ps_pad_layout'));
  set padLayout(PadLayout v) => _p.setString('ps_pad_layout', v.encode());
}
