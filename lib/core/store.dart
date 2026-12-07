// SPDX-License-Identifier: AGPL-3.0-only
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'models.dart';
import 'psn.dart';

/// Registration keys, PSN tokens and the account id are credentials: keep them
/// in the OS keystore (Android Keystore / iOS Keychain), never in plain prefs.
class Store {
  Store._();
  static final Store instance = Store._();

  static const _storage = FlutterSecureStorage();
  static const _kAccountId = 'psn_account_id';
  static const _kAccess = 'psn_access_token';
  static const _kRefresh = 'psn_refresh_token';
  static const _kExpiry = 'psn_expires_at';
  static const _kDuid = 'psn_client_duid';
  static const _kConsoles = 'consoles';

  Future<String?> accountId() => _storage.read(key: _kAccountId);

  Future<PsnAuth?> psnAuth() async {
    final acc = await _storage.read(key: _kAccountId);
    final access = await _storage.read(key: _kAccess);
    final refresh = await _storage.read(key: _kRefresh);
    final exp = await _storage.read(key: _kExpiry);
    if (acc == null || access == null || refresh == null || exp == null) return null;
    return PsnAuth(
      accountId: acc,
      accessToken: access,
      refreshToken: refresh,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(int.parse(exp)),
    );
  }

  Future<void> savePsnAuth(PsnAuth a) async {
    await _storage.write(key: _kAccountId, value: a.accountId);
    await _storage.write(key: _kAccess, value: a.accessToken);
    await _storage.write(key: _kRefresh, value: a.refreshToken);
    await _storage.write(key: _kExpiry, value: a.expiresAt.millisecondsSinceEpoch.toString());
  }

  Future<void> clearPsn() async {
    for (final k in [_kAccountId, _kAccess, _kRefresh, _kExpiry]) {
      await _storage.delete(key: k);
    }
  }

  /// This device's PSN client id; generated once and reused for every login.
  Future<String> duid(String Function() generate) async {
    final existing = await _storage.read(key: _kDuid);
    if (existing != null && existing.isNotEmpty) return existing;
    final d = generate();
    await _storage.write(key: _kDuid, value: d);
    return d;
  }

  Future<List<RegisteredConsole>> consoles() async {
    final raw = await _storage.read(key: _kConsoles);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => RegisteredConsole.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveConsoles(List<RegisteredConsole> list) =>
      _storage.write(key: _kConsoles, value: jsonEncode(list.map((e) => e.toJson()).toList()));

  Future<void> upsertConsole(RegisteredConsole c) async {
    final list = await consoles();
    list.removeWhere((e) => e.id == c.id);
    list.add(c);
    await saveConsoles(list);
  }

  Future<void> removeConsole(String id) async {
    final list = await consoles();
    list.removeWhere((e) => e.id == id);
    await saveConsoles(list);
  }
}
