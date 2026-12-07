import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 원격 설정 값(현재 플랫폼 기준으로 정리된 결과).
class AppRemoteConfig {
  /// 이 빌드번호 미만이면 강제 업데이트.
  final int minBuild;

  /// 점검 모드 여부.
  final bool maintenance;

  /// 점검 안내 문구.
  final String? maintenanceMessage;

  /// 스토어 업데이트 URL.
  final String? updateUrl;

  /// 홈 하단 배너 광고 노출 여부.
  final bool adsBanner;

  const AppRemoteConfig({
    this.minBuild = 0,
    this.maintenance = false,
    this.maintenanceMessage,
    this.updateUrl,
    this.adsBanner = true,
  });
}

/// Firebase Remote Config(프로젝트 kz-remote-app). 콘솔에서 값만 바꿔 게시하면 재배포 없이 반영.
///
/// | 키                       | 유형   | 설명                              |
/// |--------------------------|--------|-----------------------------------|
/// | force_min_build_ios      | 숫자   | 이 빌드 미만이면 iOS 강제 업데이트 |
/// | force_min_build_android  | 숫자   | 이 빌드 미만이면 안드 강제 업데이트 |
/// | maintenance_ios          | 불리언 | iOS 점검 모드                      |
/// | maintenance_android      | 불리언 | 안드 점검 모드                     |
/// | maintenance_message      | 문자열 | 점검 화면 문구(공용)               |
/// | update_url_ios           | 문자열 | 앱스토어 주소                      |
/// | update_url_android       | 문자열 | 플레이스토어 주소                  |
/// | ads_banner_enabled_ios   | 불리언 | iOS 홈 배너 광고                   |
/// | ads_banner_enabled_android | 불리언 | 안드 홈 배너 광고                |
///
/// 실패하면 null(=그냥 앱 진입). 네트워크가 없다고 앱을 막지 않는다.
class AppRemoteConfigService {
  AppRemoteConfigService._();

  static const _defaults = <String, dynamic>{
    'force_min_build_ios': 0,
    'force_min_build_android': 0,
    'maintenance_ios': false,
    'maintenance_android': false,
    'maintenance_message': '',
    'update_url_ios': '',
    'update_url_android': 'https://play.google.com/store/apps/details?id=com.tataku.kzplay',
    'ads_banner_enabled_ios': true,
    'ads_banner_enabled_android': true,
  };

  static Future<AppRemoteConfig?> fetch() async {
    try {
      final rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 8),
        minimumFetchInterval: Duration.zero, // 부팅 게이트라 항상 최신값
      ));
      await rc.setDefaults(_defaults);
      await rc.fetchAndActivate();

      final ios = Platform.isIOS;
      final msg = rc.getString('maintenance_message').trim();
      final url = rc.getString(ios ? 'update_url_ios' : 'update_url_android').trim();
      return AppRemoteConfig(
        minBuild: rc.getInt(ios ? 'force_min_build_ios' : 'force_min_build_android'),
        maintenance: rc.getBool(ios ? 'maintenance_ios' : 'maintenance_android'),
        maintenanceMessage: msg.isEmpty ? null : msg,
        updateUrl: url.isEmpty ? null : url,
        adsBanner: rc.getBool(ios ? 'ads_banner_enabled_ios' : 'ads_banner_enabled_android'),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<int> currentBuild() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber) ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
