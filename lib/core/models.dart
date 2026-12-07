// SPDX-License-Identifier: AGPL-3.0-only

/// Console found on the LAN by broadcast discovery.
class DiscoveredHost {
  DiscoveredHost({
    required this.state,
    required this.addr,
    required this.name,
    required this.type,
    required this.id,
    this.systemVersion,
    this.appName,
  });

  factory DiscoveredHost.fromJson(Map<String, dynamic> j) => DiscoveredHost(
        state: j['state'] as String? ?? 'unknown',
        addr: j['addr'] as String? ?? '',
        name: j['name'] as String? ?? '',
        type: j['type'] as String? ?? '',
        id: (j['id'] as String? ?? '').toLowerCase(),
        systemVersion: j['system_version'] as String?,
        appName: j['app_name'] as String?,
      );

  final String state; // ready | standby | unknown
  final String addr;
  final String name;
  final String type; // PS4 | PS5
  final String id; // MAC hex, lowercase
  final String? systemVersion;
  final String? appName;

  bool get isPs5 => type.toUpperCase().contains('PS5');
  bool get isReady => state == 'ready';
  bool get isStandby => state == 'standby';

  /// ChiakiTarget used for registration, picked from the firmware version.
  int get registTarget {
    if (isPs5) return 1000100; // PS5_1
    final v = systemVersion ?? '';
    // unknown firmware → assume current (PS4_10)
    final major = v.length >= 2 ? (int.tryParse(v.substring(0, 2)) ?? 99) : 99;
    if (major >= 8) return 1000; // PS4_10
    if (major >= 7) return 900; // PS4_9
    return 800; // PS4_8
  }
}

/// Console registered with a PIN; keys stay on this device only.
class RegisteredConsole {
  RegisteredConsole({
    required this.id,
    required this.nickname,
    required this.target,
    required this.registKey,
    required this.rpKey,
    required this.lastAddr,
  });

  factory RegisteredConsole.fromJson(Map<String, dynamic> j) => RegisteredConsole(
        id: j['id'] as String,
        nickname: j['nickname'] as String? ?? '',
        target: j['target'] as int,
        registKey: j['regist_key'] as String,
        rpKey: j['rp_key'] as String,
        lastAddr: j['last_addr'] as String? ?? '',
      );

  final String id; // MAC hex, lowercase
  final String nickname;
  final int target;
  final String registKey; // hex of 16 bytes
  final String rpKey; // hex of 16 bytes
  String lastAddr;

  bool get isPs5 => target >= 1000000;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nickname': nickname,
        'target': target,
        'regist_key': registKey,
        'rp_key': rpKey,
        'last_addr': lastAddr,
      };
}

/// Console linked to the PSN account (reachable from anywhere via hole punching).
class PsnConsole {
  PsnConsole({required this.name, required this.duid, required this.isPs5, required this.remotePlayEnabled});

  factory PsnConsole.fromJson(Map<String, dynamic> j) => PsnConsole(
        name: j['name'] as String? ?? '',
        duid: j['duid'] as String,
        isPs5: j['ps5'] == true,
        remotePlayEnabled: j['enabled'] == true,
      );

  final String name;
  final String duid; // hex, 32 bytes
  final bool isPs5;
  final bool remotePlayEnabled;
}
