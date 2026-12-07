// SPDX-License-Identifier: AGPL-3.0-only
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:kzplay/core/app_locale.dart';
import 'package:kzplay/l10n/l10n.dart';
import 'package:kzplay/ui/app_info_screen.dart';
import 'package:kzplay/ui/app_settings_screen.dart';
import 'package:kzplay/ui/feedback_screen.dart';
import 'package:kzplay/ui/guide_screen.dart';

void main() {
  PackageInfo.setMockInitialValues(appName: 'KZ remote', packageName: 'com.tataku.kzplay', version: '1.1.0', buildNumber: '2', buildSignature: '');
  for (final code in AppLocale.names.keys) {
    for (final screen in const [AppSettingsScreen(), FeedbackScreen(), AppInfoScreen(), ChangelogScreen(), GuideScreen()]) {
      testWidgets('${screen.runtimeType} renders in $code at 360dp', (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          locale: AppLocale.parse(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('system locale resolution', () {
    final s = AppLocalizations.supportedLocales;
    expect(AppLocale.resolve(const [Locale('zh', 'TW')], s), AppLocale.parse('zh_Hant'));
    expect(AppLocale.resolve(const [Locale('zh', 'CN')], s), const Locale('zh'));
    expect(AppLocale.resolve(const [Locale('ja', 'JP')], s).languageCode, 'ja');
    expect(AppLocale.resolve(const [Locale('fr', 'FR')], s), const Locale('en'));
  });
}
