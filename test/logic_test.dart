// SPDX-License-Identifier: AGPL-3.0-only
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kzplay/core/models.dart';
import 'package:kzplay/core/psn.dart';
import 'package:kzplay/native/kz_native.dart';

DiscoveredHost host(String type, String? ver) =>
    DiscoveredHost(state: 'ready', addr: '1.2.3.4', name: 'x', type: type, id: 'aa', systemVersion: ver);

void main() {
  test('PSN user_id → base64 of 8-byte little endian (chiaki-ng script)', () {
    final id = BigInt.parse('1234567890123456789');
    final b = base64Decode(Psn.userIdToAccountId(id));
    expect(b.length, 8);
    var v = BigInt.zero;
    for (var i = 7; i >= 0; i--) {
      v = (v << 8) | BigInt.from(b[i]);
    }
    expect(v, id);
  });

  test('regist target from console type / firmware', () {
    expect(host('PS5', '01000000').registTarget, 1000100);
    expect(host('PS4', '11020001').registTarget, 1000);
    expect(host('PS4', '08000000').registTarget, 1000);
    expect(host('PS4', '07020001').registTarget, 900);
    expect(host('PS4', '06500000').registTarget, 800);
    expect(host('PS4', null).registTarget, 1000);
  });

  test('hexToBytes', () {
    expect(hexToBytes('00ff10'), [0, 255, 16]);
  });

  test('RegisteredConsole json round trip', () {
    final c = RegisteredConsole(id: 'ab', nickname: 'PS5-1', target: 1000100, registKey: '00' * 16, rpKey: '11' * 16, lastAddr: '10.0.0.2');
    final d = RegisteredConsole.fromJson(jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>);
    expect(d.isPs5, true);
    expect(d.rpKey, c.rpKey);
    expect(d.lastAddr, '10.0.0.2');
  });
}
