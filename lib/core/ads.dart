import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob 배너 광고(홈 하단만). 게임 플레이 화면에는 절대 넣지 않는다.
///
/// - 디버그 빌드는 늘 구글 테스트 광고, 릴리즈 빌드는 아래 실제 광고 단위.
/// - 원격 설정 `ads_banner_enabled_ios/android`(기본 true)로 재배포 없이 끌 수 있다.
/// - 유럽 등 동의가 필요한 지역은 구글 UMP 동의 창을 먼저 띄우고, 동의 결과에 따라 광고를 요청한다.
class Ads {
  Ads._();

  // AdMob 콘솔(앱: KZ remote)에서 발급한 배너 광고 단위 ID. 비어 있으면 위 규칙대로 동작.
  static const _androidBanner = '';
  static const _iosBanner = '';

  // 구글 공식 테스트 광고 단위(적응형 배너).
  static const _testAndroidBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testIosBanner = 'ca-app-pub-3940256099942544/2435281174';

  /// 원격 설정으로 켜고 끈다. RemoteGate가 값을 넣는다.
  static final enabled = ValueNotifier<bool>(true);

  /// SDK 초기화·동의 확인이 끝나 광고를 요청해도 되는 상태.
  static final ready = ValueNotifier<bool>(false);

  static bool _started = false;

  static String? get bannerUnitId {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return null;
    // 개발 빌드는 늘 테스트 광고(내 광고를 눌러 계정이 정지되는 일 방지).
    if (kDebugMode) return Platform.isIOS ? _testIosBanner : _testAndroidBanner;
    final real = Platform.isIOS ? _iosBanner : _androidBanner;
    return real.isEmpty ? null : real;
  }

  /// 앱 시작 후 한 번. 실패해도 앱 동작에는 영향 없음(광고만 안 나온다).
  static Future<void> start() async {
    if (_started || bannerUnitId == null) return;
    _started = true;
    try {
      await _consent();
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      ready.value = true;
    } catch (_) {}
  }

  static Future<void> _consent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) {
        if (!done.isCompleted) done.complete();
      }),
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(const Duration(seconds: 15), onTimeout: () {});
  }

  /// 설정 > 개인정보 선택(유럽 등 동의가 필요한 지역에서만 보인다).
  static Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  static Future<void> showPrivacyOptions() {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) {
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }
}
