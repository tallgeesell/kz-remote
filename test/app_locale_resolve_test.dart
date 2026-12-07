import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kzplay/core/app_locale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:kzplay/l10n/gen/app_localizations.dart';

void main() {
  final s = AppLocalizations.supportedLocales;
  String r(List<Locale> d) => AppLocale.code(AppLocale.resolve(d, s));
  test('기기 언어를 따른다', () {
    expect(r([const Locale('ko', 'KR')]), 'ko');
    expect(r([const Locale('en', 'US')]), 'en');
    expect(r([const Locale('ja', 'JP')]), 'ja');
    expect(r([const Locale('zh', 'CN')]), 'zh');
    expect(r([const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN')]), 'zh');
    expect(r([const Locale('zh', 'TW')]), 'zh_Hant');
    expect(r([const Locale('zh', 'HK')]), 'zh_Hant');
    expect(r([const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')]), 'zh_Hant');
    expect(r([const Locale('fr', 'FR')]), 'en'); // 미지원 → 영어
    expect(r([const Locale('fr', 'FR'), const Locale('ja', 'JP')]), 'ja'); // 두 번째 선호 언어
  });

  // 실제 앱과 같은 설정(사용자가 언어를 고르지 않음 = locale null)으로 띄우면 기기 언어로 나온다.
  for (final c in [('ja', 'JP', 'ja'), ('en', 'US', 'en'), ('zh', 'TW', 'zh_Hant'), ('fr', 'FR', 'en'), ('ko', 'KR', 'ko')]) {
    testWidgets('기기 ${c.$1}_${c.$2} → ${c.$3}', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(c.$1, c.$2)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      Locale? got;
      await tester.pumpWidget(MaterialApp(
        locale: null,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        localeListResolutionCallback: (d, s) => AppLocale.resolve(d, s),
        home: Builder(builder: (ctx) { got = Localizations.localeOf(ctx); return const SizedBox(); }),
      ));
      await tester.pumpAndSettle();
      expect(AppLocale.code(got!), c.$3);
    });
  }
}
