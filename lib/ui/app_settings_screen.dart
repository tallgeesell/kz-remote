import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/ads.dart';
import '../core/app_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart' show KzColors;
import 'app_info_screen.dart';
import 'feedback_screen.dart';
import 'guide_screen.dart';
import 'settings_widgets.dart';

/// 앱 설정: 앱 카드 · 언어 · 건의·문의 · 업데이트 내역 · 앱 정보.
class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  String? _version, _build;
  bool _adPrivacy = false; // 유럽 등 동의가 필요한 지역에서만 보인다

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform()
        .then((p) {
          if (mounted) setState(() { _version = p.version; _build = p.buildNumber; });
        })
        .catchError((_) {});
    Ads.privacyOptionsRequired().then((v) {
      if (mounted && v) setState(() => _adPrivacy = true);
    });
  }

  void _push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  Future<void> _pickLanguage() async {
    final l = context.l10n;
    final current = AppLocale.notifier.value == null ? '' : AppLocale.code(AppLocale.notifier.value!);
    final options = {'': l.languageSystem, ...AppLocale.names};
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: KzColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l.language, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KzColors.text)),
            ),
            for (final e in options.entries)
              InkWell(
                onTap: () => Navigator.pop(ctx, e.key),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.value,
                          style: TextStyle(
                            fontSize: 16,
                            color: KzColors.text,
                            fontWeight: e.key == current ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (e.key == current) const Icon(Icons.check_rounded, size: 22, color: KzColors.accent),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null) return;
    await AppLocale.set(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final loc = AppLocale.notifier.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        children: [
          // 앱 카드: 누르면 앱 정보
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Material(
              color: KzColors.surface,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _push(const AppInfoScreen()),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const KzAppIcon(size: 56),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('KZ remote', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KzColors.text)),
                            const SizedBox(height: 3),
                            Text(
                              _version == null ? '' : '${l.version} $_version',
                              style: const TextStyle(fontSize: 14, color: KzColors.sub),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFF5C616B)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          KzSettingsGroup(
            title: l.sectionGeneral,
            children: [
              KzSettingsTile(
                icon: Icons.translate_rounded,
                title: l.language,
                value: loc == null ? l.languageSystem : AppLocale.names[AppLocale.code(loc)],
                onTap: _pickLanguage,
              ),
              if (_adPrivacy)
                KzSettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: l.adPrivacy,
                  subtitle: l.adPrivacySub,
                  onTap: Ads.showPrivacyOptions,
                ),
            ],
          ),
          KzSettingsGroup(
            title: l.sectionSupport,
            children: [
              KzSettingsTile(
                icon: Icons.menu_book_outlined,
                title: l.guide,
                subtitle: l.guideSub,
                onTap: () => _push(const GuideScreen()),
              ),
              KzSettingsTile(
                icon: Icons.chat_bubble_outline_rounded,
                title: l.feedback,
                subtitle: l.feedbackSub,
                onTap: () => _push(const FeedbackScreen()),
              ),
            ],
          ),
          KzSettingsGroup(
            title: l.sectionInfo,
            children: [
              KzSettingsTile(
                icon: Icons.auto_awesome_outlined,
                title: l.changelog,
                value: _version == null ? null : 'v$_version',
                onTap: () => _push(const ChangelogScreen()),
              ),
              KzSettingsTile(
                icon: Icons.info_outline_rounded,
                title: l.appInfo,
                value: _build == null ? null : '$_version ($_build)',
                onTap: () => _push(const AppInfoScreen()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
