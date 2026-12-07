import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱 언어 선택(이 기기에만 저장). null = 시스템 언어를 따른다.
class AppLocale {
  AppLocale._();

  static const _key = 'app_locale';
  static final notifier = ValueNotifier<Locale?>(null);

  /// 설정 화면에 보일 순서. 이름은 그 나라 말로 쓴다.
  static const names = {'ko': '한국어', 'en': 'English', 'ja': '日本語', 'zh': '简体中文', 'zh_Hant': '繁體中文'};

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      notifier.value = parse(p.getString(_key));
    } catch (_) {}
    _pushNative(notifier.value);
  }

  static Future<void> set(String? code) async {
    notifier.value = parse(code);
    _pushNative(notifier.value);
    final p = await SharedPreferences.getInstance();
    code == null ? await p.remove(_key) : await p.setString(_key, code);
  }

  /// 네이티브 쪽(녹화 저장 토스트 등)도 같은 언어로 말하게 알려 준다. null = 시스템 언어.
  static void _pushNative(Locale? l) {
    final tag = l == null ? null : (code(l) == 'zh_Hant' ? 'zh-TW' : (l.languageCode == 'zh' ? 'zh-CN' : l.languageCode));
    const MethodChannel('kzplay/system').invokeMethod('setLocale', {'tag': tag}).catchError((_) => null);
  }

  static Locale? parse(String? code) => switch (code) {
    null || '' => null,
    'zh_Hant' => const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    _ => Locale(code),
  };

  static String code(Locale l) => l.languageCode == 'zh' && l.scriptCode == 'Hant' ? 'zh_Hant' : l.languageCode;

  /// 시스템 언어 → 지원 언어. 대만·홍콩·마카오 중국어는 번체, 지원하지 않는 언어는 영어.
  static Locale resolve(List<Locale>? device, Iterable<Locale> supported) {
    for (final l in device ?? const <Locale>[]) {
      if (l.languageCode == 'zh') {
        final hant = l.scriptCode == 'Hant' || const {'TW', 'HK', 'MO'}.contains(l.countryCode);
        return hant ? parse('zh_Hant')! : const Locale('zh');
      }
      for (final s in supported) {
        if (s.languageCode == l.languageCode && s.scriptCode == null) return s;
      }
    }
    return const Locale('en');
  }
}
