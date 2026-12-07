// SPDX-License-Identifier: AGPL-3.0-only
// dart:ffi bindings for native/src/kz_bridge.h
// ignore_for_file: library_private_types_in_public_api
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

typedef KzJsonCbNative = Void Function(Int64 tag, Pointer<Utf8> json);

typedef _InitN = Int32 Function();
typedef _InitD = int Function();
typedef _FreeN = Void Function(Pointer<Void>);
typedef _FreeD = void Function(Pointer<Void>);
typedef _ErrStrN = Pointer<Utf8> Function(Int32);
typedef _ErrStrD = Pointer<Utf8> Function(int);

typedef _DiscStartN = Pointer<Void> Function(Pointer<NativeFunction<KzJsonCbNative>>, Int64, Pointer<Int32>);
typedef _DiscStartD = Pointer<Void> Function(Pointer<NativeFunction<KzJsonCbNative>>, int, Pointer<Int32>);
typedef _PtrVoidN = Void Function(Pointer<Void>);
typedef _PtrVoidD = void Function(Pointer<Void>);
typedef _PtrIntN = Int32 Function(Pointer<Void>);
typedef _PtrIntD = int Function(Pointer<Void>);

typedef _WakeupN = Int32 Function(Pointer<Utf8>, Pointer<Uint8>, Bool);
typedef _WakeupD = int Function(Pointer<Utf8>, Pointer<Uint8>, bool);

typedef _RegistStartN = Pointer<Void> Function(Int32, Pointer<Utf8>, Bool, Pointer<Uint8>, Uint32, Uint32,
    Pointer<NativeFunction<KzJsonCbNative>>, Int64, Pointer<Int32>);
typedef _RegistStartD = Pointer<Void> Function(int, Pointer<Utf8>, bool, Pointer<Uint8>, int, int,
    Pointer<NativeFunction<KzJsonCbNative>>, int, Pointer<Int32>);

typedef _SessionCreateN = Pointer<Void> Function(Pointer<Utf8>, Bool, Pointer<Uint8>, Pointer<Uint8>, Pointer<Uint8>,
    Int32, Int32, Int32, Pointer<NativeFunction<KzJsonCbNative>>, Int64, Pointer<Int32>);
typedef _SessionCreateD = Pointer<Void> Function(Pointer<Utf8>, bool, Pointer<Uint8>, Pointer<Uint8>, Pointer<Uint8>,
    int, int, int, Pointer<NativeFunction<KzJsonCbNative>>, int, Pointer<Int32>);

typedef _SetCtrlN = Int32 Function(Pointer<Void>, Uint32, Uint8, Uint8, Int16, Int16, Int16, Int16);
typedef _SetCtrlD = int Function(Pointer<Void>, int, int, int, int, int, int, int);
typedef _SetPinN = Int32 Function(Pointer<Void>, Pointer<Utf8>);
typedef _SetPinD = int Function(Pointer<Void>, Pointer<Utf8>);
typedef _SetCaN = Void Function(Pointer<Utf8>);
typedef _SetCaD = void Function(Pointer<Utf8>);
typedef _GenDuidN = Pointer<Utf8> Function();
typedef _GenDuidD = Pointer<Utf8> Function();
typedef _ListDevN = Pointer<Utf8> Function(Pointer<Utf8>, Bool, Pointer<Int32>);
typedef _ListDevD = Pointer<Utf8> Function(Pointer<Utf8>, bool, Pointer<Int32>);
typedef _SessionCreatePsnN = Pointer<Void> Function(Pointer<Utf8>, Bool, Pointer<Uint8>,
    Int32, Int32, Int32, Pointer<NativeFunction<KzJsonCbNative>>, Int64, Pointer<Int32>);
typedef _SessionCreatePsnD = Pointer<Void> Function(Pointer<Utf8>, bool, Pointer<Uint8>,
    int, int, int, Pointer<NativeFunction<KzJsonCbNative>>, int, Pointer<Int32>);
typedef _PsnConnectN = Int32 Function(Pointer<Void>, Pointer<Utf8>, Bool);
typedef _PsnConnectD = int Function(Pointer<Void>, Pointer<Utf8>, bool);

typedef _SetMutedN = Void Function(Pointer<Void>, Bool);
typedef _SetMutedD = void Function(Pointer<Void>, bool);
typedef _StatsN = Void Function(Pointer<Void>, Pointer<Double>);
typedef _StatsD = void Function(Pointer<Void>, Pointer<Double>);

class KzException implements Exception {
  KzException(this.code, this.message);
  final int code;
  final String message;
  @override
  String toString() => 'KzException($code): $message';
}

/// Raw bindings. One instance per isolate.
class KzNative {
  KzNative._(DynamicLibrary lib)
      : init = lib.lookupFunction<_InitN, _InitD>('kz_init'),
        free = lib.lookupFunction<_FreeN, _FreeD>('kz_free'),
        _errorString = lib.lookupFunction<_ErrStrN, _ErrStrD>('kz_error_string'),
        discoveryStart = lib.lookupFunction<_DiscStartN, _DiscStartD>('kz_discovery_start'),
        discoveryStop = lib.lookupFunction<_PtrVoidN, _PtrVoidD>('kz_discovery_stop'),
        wakeup = lib.lookupFunction<_WakeupN, _WakeupD>('kz_wakeup'),
        registStart = lib.lookupFunction<_RegistStartN, _RegistStartD>('kz_regist_start'),
        registStop = lib.lookupFunction<_PtrVoidN, _PtrVoidD>('kz_regist_stop'),
        registFree = lib.lookupFunction<_PtrVoidN, _PtrVoidD>('kz_regist_free'),
        sessionCreate = lib.lookupFunction<_SessionCreateN, _SessionCreateD>('kz_session_create'),
        sessionStart = lib.lookupFunction<_PtrIntN, _PtrIntD>('kz_session_start'),
        sessionStop = lib.lookupFunction<_PtrIntN, _PtrIntD>('kz_session_stop'),
        sessionJoin = lib.lookupFunction<_PtrIntN, _PtrIntD>('kz_session_join'),
        sessionFree = lib.lookupFunction<_PtrVoidN, _PtrVoidD>('kz_session_free'),
        sessionSetController = lib.lookupFunction<_SetCtrlN, _SetCtrlD>('kz_session_set_controller'),
        sessionSetLoginPin = lib.lookupFunction<_SetPinN, _SetPinD>('kz_session_set_login_pin'),
        sessionGotoBed = lib.lookupFunction<_PtrIntN, _PtrIntD>('kz_session_goto_bed'),
        sessionSetMuted = lib.lookupFunction<_SetMutedN, _SetMutedD>('kz_session_set_muted'),
        setCaFile = lib.lookupFunction<_SetCaN, _SetCaD>('kz_set_ca_file'),
        _generateDuid = lib.lookupFunction<_GenDuidN, _GenDuidD>('kz_generate_duid'),
        psnListDevices = lib.lookupFunction<_ListDevN, _ListDevD>('kz_psn_list_devices'),
        sessionCreatePsn = lib.lookupFunction<_SessionCreatePsnN, _SessionCreatePsnD>('kz_session_create_psn'),
        sessionPsnConnect = lib.lookupFunction<_PsnConnectN, _PsnConnectD>('kz_session_psn_connect'),
        sessionPsnCancel = lib.lookupFunction<_PtrVoidN, _PtrVoidD>('kz_session_psn_cancel'),
        sessionGetStats = _lookupStats(lib);

  // Newer symbol: an older native build (e.g. iOS framework not rebuilt yet) just lacks the feature.
  static _StatsD? _lookupStats(DynamicLibrary lib) {
    if (!lib.providesSymbol('kz_session_get_stats')) return null;
    return lib.lookupFunction<_StatsN, _StatsD>('kz_session_get_stats');
  }

  static KzNative? _instance;
  static KzNative get instance {
    final existing = _instance;
    if (existing != null) return existing;
    final n = KzNative._(_open());
    final err = n.init();
    if (err != 0) throw KzException(err, n.errorString(err));
    _instance = n;
    return n;
  }

  static DynamicLibrary _open() => Platform.isAndroid
      ? DynamicLibrary.open('libkzplay_native.so')
      : DynamicLibrary.process(); // iOS: statically linked into Runner

  final _InitD init;
  final _FreeD free;
  final _ErrStrD _errorString;
  final _DiscStartD discoveryStart;
  final _PtrVoidD discoveryStop;
  final _WakeupD wakeup;
  final _RegistStartD registStart;
  final _PtrVoidD registStop;
  final _PtrVoidD registFree;
  final _SessionCreateD sessionCreate;
  final _PtrIntD sessionStart;
  final _PtrIntD sessionStop;
  final _PtrIntD sessionJoin;
  final _PtrVoidD sessionFree;
  final _SetCtrlD sessionSetController;
  final _SetPinD sessionSetLoginPin;
  final _PtrIntD sessionGotoBed;
  final _SetMutedD sessionSetMuted;
  final _SetCaD setCaFile;
  final _GenDuidD _generateDuid;
  final _ListDevD psnListDevices;
  final _SessionCreatePsnD sessionCreatePsn;
  final _PsnConnectD sessionPsnConnect;
  final _PtrVoidD sessionPsnCancel;
  final _StatsD? sessionGetStats;

  /// Must run once in the main isolate before the first [instance] use:
  /// TLS trust for PSN (curl inside chiaki) comes from this PEM file.
  static void configure({String? caFile}) {
    if (_instance != null) return;
    if (caFile != null) {
      final lib = _open();
      final setCa = lib.lookupFunction<_SetCaN, _SetCaD>('kz_set_ca_file');
      final p = caFile.toNativeUtf8();
      setCa(p);
      calloc.free(p);
    }
    instance; // kz_init
  }

  String generateDuid() {
    final p = _generateDuid();
    if (p == nullptr) throw KzException(-1, 'duid generation failed');
    try {
      return p.toDartString();
    } finally {
      free(p.cast());
    }
  }

  String errorString(int err) => _errorString(err).toDartString();

  /// Reads and frees a JSON string handed over by a native callback.
  Map<String, dynamic> takeJson(Pointer<Utf8> p) {
    try {
      return jsonDecode(p.toDartString()) as Map<String, dynamic>;
    } finally {
      free(p.cast());
    }
  }

  void check(int err) {
    if (err != 0) throw KzException(err, errorString(err));
  }
}

/// Copies bytes into a native buffer. Caller frees with [calloc.free].
Pointer<Uint8> kzBytes(Uint8List bytes) {
  final p = calloc<Uint8>(bytes.isEmpty ? 1 : bytes.length);
  p.asTypedList(bytes.length).setAll(0, bytes);
  return p;
}

Uint8List hexToBytes(String hex) {
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}
