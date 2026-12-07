// SPDX-License-Identifier: AGPL-3.0-only
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart';

import 'core/app_locale.dart';
import 'l10n/l10n.dart';
import 'native/kz_native.dart';

import 'ui/home_screen.dart';
import 'ui/remote_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? caFile;
  try {
    // System CAs as PEM for OpenSSL inside chiaki (PSN TLS).
    caFile = await const MethodChannel('kzplay/system').invokeMethod<String>('caBundle');
  } catch (_) {}
  KzNative.configure(caFile: caFile);
  // Firebase: 설치·사용자 수(Analytics) + 강제 업데이트(Remote Config). 실패해도 앱은 연다.
  try {
    final opts = DefaultFirebaseOptions.currentPlatform;
    if (opts != null) {
      await Firebase.initializeApp(options: opts);
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    }
  } catch (_) {}
  await AppLocale.load();
  runApp(const KzPlayApp());
}

class KzColors {
  static const bg = Color(0xFF0E0F12);
  static const surface = Color(0xFF1A1C21);
  static const line = Color(0xFF2A2D34);
  static const text = Color(0xFFF2F3F5);
  static const sub = Color(0xFF9AA0AA);
  static const accent = Color(0xFFFF7A1A); // Kollectorz orange — small accents only
}

class KzPlayApp extends StatelessWidget {
  const KzPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: KzColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: KzColors.accent,
        surface: KzColors.surface,
        onSurface: KzColors.text,
      ),
    );
    return ValueListenableBuilder<Locale?>(
      valueListenable: AppLocale.notifier,
      builder: (context, locale, _) => MaterialApp(
      title: 'KZ remote',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeListResolutionCallback: (device, supported) => AppLocale.resolve(device, supported),
      theme: base.copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: KzColors.bg,
          foregroundColor: KzColors.text,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: KzColors.text),
        ),
        textTheme: base.textTheme.apply(bodyColor: KzColors.text, displayColor: KzColors.text),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: KzColors.text,
            foregroundColor: KzColors.bg,
            minimumSize: const Size(0, 44),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: InputBorder.none,
          hintStyle: TextStyle(color: KzColors.sub, fontSize: 16),
        ),
      ),
      home: const RemoteGate(child: HomeScreen()),
      ),
    );
  }
}
