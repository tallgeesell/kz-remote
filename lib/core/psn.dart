// SPDX-License-Identifier: AGPL-3.0-only
// PSN OAuth, same flow as chiaki-ng (gui/src/psntoken.cpp, psnaccountid.cpp).
// The token is needed for Remote Play over the internet (hole punching).
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'store.dart';

class PsnAuth {
  PsnAuth({required this.accountId, required this.accessToken, required this.refreshToken, required this.expiresAt});
  final String accountId; // base64 of 8-byte LE user_id
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
}

class PsnAuthExpired implements Exception {}

/// PSN 요청 실패. 화면에서 [kind]·[status]로 그 나라 말 문구를 만든다.
enum PsnErrorKind { token, noToken, account, noAccountId }

class PsnRequestFailed implements Exception {
  PsnRequestFailed(this.kind, [this.status]);
  final PsnErrorKind kind;
  final int? status;
  @override
  String toString() => 'PsnRequestFailed(${kind.name}${status != null ? ', $status' : ''})';
}

class Psn {
  // Public client of Sony's Remote Play PC app (as used by chiaki-ng).
  static const clientId = 'ba495a24-818c-472b-b12d-ff231c1b5745';
  static const _clientSecret = 'mvaiZkRsAsI1IBkY';
  static const redirectUri = 'https://remoteplay.dl.playstation.net/remoteplay/redirect';
  static const _tokenUrl = 'https://auth.api.sonyentertainmentnetwork.com/2.0/oauth/token';
  static const _scope = 'psn:clientapp referenceDataService:countryConfig.read '
      'pushNotification:webSocket.desktop.connect sessionManager:remotePlaySession.system.update';

  /// [duid]: this device's id (kz_generate_duid). Holepunch tokens must be issued with it.
  static Uri loginUri(String duid) => Uri.parse('https://auth.api.sonyentertainmentnetwork.com/2.0/oauth/authorize').replace(
        queryParameters: {
          'service_entity': 'urn:service-entity:psn',
          'response_type': 'code',
          'client_id': clientId,
          'redirect_uri': redirectUri,
          'scope': _scope,
          'request_locale': 'ko_KR',
          'ui': 'pr',
          'service_logo': 'ps',
          'layout_type': 'popup',
          'smcid': 'remoteplay',
          'prompt': 'always',
          'PlatformPrivacyWs1': 'minimal',
          'duid': duid,
        },
      );

  static String get _basicAuth => 'Basic ${base64Encode(utf8.encode('$clientId:$_clientSecret'))}';

  static Future<Map<String, dynamic>> _token(String body) async {
    final res = await http.post(
      Uri.parse(_tokenUrl),
      headers: {'Authorization': _basicAuth, 'Content-Type': 'application/x-www-form-urlencoded'},
      body: body,
    );
    if (res.statusCode == 400 || res.statusCode == 401) throw PsnAuthExpired();
    if (res.statusCode != 200) throw PsnRequestFailed(PsnErrorKind.token, res.statusCode);
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    if (j['access_token'] == null) throw PsnRequestFailed(PsnErrorKind.noToken);
    return j;
  }

  static DateTime _expiry(Map<String, dynamic> j) =>
      DateTime.now().add(Duration(seconds: (j['expires_in'] as num?)?.toInt() ?? 3600));

  /// OAuth code → tokens + account id. Everything is saved in secure storage.
  static Future<PsnAuth> loginWithCode(String code) async {
    final j = await _token('grant_type=authorization_code&code=${Uri.encodeQueryComponent(code)}'
        '&scope=${Uri.encodeQueryComponent(_scope)}&redirect_uri=${Uri.encodeQueryComponent(redirectUri)}');
    final access = j['access_token'] as String;
    final infoRes = await http.get(
      Uri.parse('$_tokenUrl/${Uri.encodeComponent(access)}'),
      headers: {'Authorization': _basicAuth},
    );
    if (infoRes.statusCode != 200) throw PsnRequestFailed(PsnErrorKind.account, infoRes.statusCode);
    final userId = (jsonDecode(infoRes.body) as Map<String, dynamic>)['user_id'];
    if (userId == null) throw PsnRequestFailed(PsnErrorKind.noAccountId);
    final auth = PsnAuth(
      accountId: userIdToAccountId(BigInt.parse(userId.toString())),
      accessToken: access,
      refreshToken: j['refresh_token'] as String? ?? '',
      expiresAt: _expiry(j),
    );
    await Store.instance.savePsnAuth(auth);
    return auth;
  }

  /// Valid access token, refreshed when it expires within 5 minutes.
  /// Throws [PsnAuthExpired] when the user must log in again.
  static Future<PsnAuth> validAuth() async {
    final auth = await Store.instance.psnAuth();
    if (auth == null || auth.refreshToken.isEmpty) throw PsnAuthExpired();
    if (auth.expiresAt.isAfter(DateTime.now().add(const Duration(minutes: 5)))) return auth;
    final j = await _token('grant_type=refresh_token&refresh_token=${Uri.encodeQueryComponent(auth.refreshToken)}'
        '&scope=${Uri.encodeQueryComponent(_scope)}&redirect_uri=${Uri.encodeQueryComponent(redirectUri)}');
    final fresh = PsnAuth(
      accountId: auth.accountId,
      accessToken: j['access_token'] as String,
      refreshToken: (j['refresh_token'] as String?) ?? auth.refreshToken,
      expiresAt: _expiry(j),
    );
    await Store.instance.savePsnAuth(fresh);
    return fresh;
  }

  static String userIdToAccountId(BigInt userId) {
    final bytes = Uint8List(8);
    var v = userId;
    for (var i = 0; i < 8; i++) {
      bytes[i] = (v & BigInt.from(0xff)).toInt();
      v = v >> 8;
    }
    return base64Encode(bytes);
  }
}
