import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'secrets.dart';

/// 이 기기·앱을 알아보는 정보(설치 보고와 건의·문의가 같이 쓴다).
class DeviceIdentity {
  DeviceIdentity._(this.id, this.platform, this.model, this.os, this.appVersion, this.build);
  final String id; // 안드 a-<ANDROID_ID>, iOS i-<identifierForVendor>
  final String platform;
  final String model;
  final String os;
  final String appVersion;
  final int build;

  static DeviceIdentity? _cached;

  static Future<DeviceIdentity?> get() async {
    if (_cached != null) return _cached;
    final info = DeviceInfoPlugin();
    final pkg = await PackageInfo.fromPlatform();
    String? id;
    String model, os, platform;
    if (Platform.isAndroid) {
      final a = await info.androidInfo;
      final aid = await const MethodChannel('kzplay/system').invokeMethod<String>('deviceId');
      id = aid == null ? null : 'a-$aid';
      model = '${a.manufacturer} ${a.model}';
      os = 'Android ${a.version.release}';
      platform = 'android';
    } else if (Platform.isIOS) {
      final i = await info.iosInfo;
      final vid = i.identifierForVendor;
      id = vid == null ? null : 'i-$vid';
      model = i.utsname.machine;
      os = 'iOS ${i.systemVersion}';
      platform = 'ios';
    } else {
      return null;
    }
    if (id == null) return null;
    return _cached = DeviceIdentity._(
      id,
      platform,
      model.length > 80 ? model.substring(0, 80) : model,
      os,
      pkg.version,
      int.tryParse(pkg.buildNumber) ?? 0,
    );
  }

  Map<String, dynamic> toRpc() => {
    'p_device_id': id,
    'p_platform': platform,
    'p_model': model,
    'p_os_version': os,
    'p_app_version': appVersion,
    'p_build': build,
  };
}

/// Supabase 공개(publishable) 키로 부르는 기록용 RPC. 이 키로는 기록 함수만 부를 수 있고
/// 목록 조회는 관리자 로그인만 가능(RLS).
class KzRpc {
  KzRpc._();
  static const _base = Secrets.supabaseRpcBase;
  static const _key = Secrets.supabasePublishableKey;

  /// 성공하면 true.
  static Future<bool> call(String fn, Map<String, dynamic> body) async {
    if (_base.isEmpty || _key.isEmpty) return false;
    final res = await http
        .post(
          Uri.parse('$_base$fn'),
          headers: {'apikey': _key, 'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    return res.statusCode < 300;
  }
}

/// 설치 기기 목록 보고 — 운영자 관리 화면의 'KZ remote 기기' 메뉴에 보인다.
/// 앱이 켜지거나 앞으로 올 때 kz_remote_device_ping RPC 호출(10분에 한 번까지).
/// 광고꺼져(tube_player)와 같은 방식.
class DeviceReporter {
  DeviceReporter._();

  static DateTime? _lastSent;

  static Future<void> report() async {
    final now = DateTime.now();
    if (_lastSent != null && now.difference(_lastSent!) < const Duration(minutes: 10)) return;
    _lastSent = now;
    try {
      final d = await DeviceIdentity.get();
      if (d == null) return;
      if (!await KzRpc.call('kz_remote_device_ping', d.toRpc())) _lastSent = null; // 실패하면 다음에 다시
    } catch (_) {
      _lastSent = null;
    }
  }
}
