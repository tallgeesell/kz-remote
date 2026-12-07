// SPDX-License-Identifier: AGPL-3.0-only
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_locale.dart';
import '../core/changelog.dart';
import '../l10n/l10n.dart';
import '../main.dart' show KzColors;
import 'settings_widgets.dart';

/// chiaki-ng(AGPL) 라이선스 전문을 Flutter 라이선스 화면에 올린다. 한 번만.
bool _licenseAdded = false;
void _addLicenses() {
  if (_licenseAdded) return;
  _licenseAdded = true;
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/licenses/chiaki-ng.txt');
    yield LicenseEntryWithLineBreaks(const ['chiaki-ng'], text);
  });
}

Future<PackageInfo?> _info() => PackageInfo.fromPlatform().then<PackageInfo?>((p) => p).catchError((_) => null);

/// 설정 > 앱 정보: 아이콘·이름·버전, 업데이트 내역, 만든 곳, 오픈소스 라이선스.
class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.appInfo)),
      body: FutureBuilder<PackageInfo?>(
        future: _info(),
        builder: (context, snap) {
          final p = snap.data;
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              const SizedBox(height: 24),
              const Center(child: KzAppIcon(size: 96)),
              const SizedBox(height: 18),
              const Center(
                child: Text('KZ remote', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: KzColors.text)),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: KzColors.surface, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    p == null ? ' ' : '${l.version} ${p.version} (${p.buildNumber})',
                    style: const TextStyle(fontSize: 14, color: KzColors.sub, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
                child: Text(
                  l.appTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, height: 1.5, color: KzColors.sub),
                ),
              ),
              KzSettingsGroup(
                children: [
                  KzSettingsTile(
                    icon: Icons.auto_awesome_outlined,
                    title: l.changelog,
                    subtitle: l.changelogSub,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangelogScreen())),
                  ),
                  KzSettingsTile(icon: Icons.storefront_outlined, title: l.developer, value: 'Kollectorz'),
                  KzSettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: l.privacyPolicy,
                    onTap: () => launchUrl(Uri.parse('https://kzremote.pages.dev/privacy'), mode: LaunchMode.externalApplication),
                  ),
                  KzSettingsTile(
                    icon: Icons.description_outlined,
                    title: l.openSource,
                    onTap: () {
                      _addLicenses();
                      showLicensePage(
                        context: context,
                        applicationName: 'KZ remote',
                        applicationVersion: p == null ? null : '${p.version} (${p.buildNumber})',
                        applicationIcon: const Padding(padding: EdgeInsets.all(12), child: KzAppIcon(size: 64)),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Center(child: Text('© 2026 Kollectorz', style: TextStyle(fontSize: 14, color: Color(0xFF5C616B)))),
            ],
          );
        },
      ),
    );
  }
}

/// 업데이트 내역: 버전마다 바뀐 것을 타임라인으로. 지금 깔린 버전은 강조.
class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = AppLocale.code(Localizations.localeOf(context));
    return Scaffold(
      appBar: AppBar(title: Text(l.changelog)),
      body: FutureBuilder<PackageInfo?>(
        future: _info(),
        builder: (context, snap) {
          final current = snap.data?.version;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 40),
            itemCount: changelog.length,
            itemBuilder: (_, i) => _Entry(
              entry: changelog[i],
              lang: lang,
              isCurrent: changelog[i].version == current,
              isLast: i == changelog.length - 1,
              currentLabel: l.currentVersionTag,
            ),
          );
        },
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.entry, required this.lang, required this.isCurrent, required this.isLast, required this.currentLabel});
  final ChangelogEntry entry;
  final String lang;
  final bool isCurrent, isLast;
  final String currentLabel;

  @override
  Widget build(BuildContext context) {
    const rail = Color(0xFF2E3138);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 타임라인: 점 + 아래로 이어지는 선
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 7),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent ? KzColors.accent : KzColors.bg,
                    border: Border.all(color: isCurrent ? KzColors.accent : const Color(0xFF5C616B), width: 2),
                  ),
                ),
                if (!isLast) Expanded(child: Container(width: 2, margin: const EdgeInsets.only(top: 6), color: rail)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('v${entry.version}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: KzColors.text)),
                      if (isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            border: Border.all(color: KzColors.accent.withValues(alpha: 0.6)),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(currentLabel, style: const TextStyle(fontSize: 14, color: KzColors.accent, fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(entry.date.replaceAll('-', '.'), style: const TextStyle(fontSize: 14, color: KzColors.sub)),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    decoration: BoxDecoration(color: KzColors.surface, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in entry.itemsFor(lang))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.only(top: 9, right: 10),
                                  decoration: const BoxDecoration(color: Color(0xFF7A808A), shape: BoxShape.circle),
                                ),
                                Expanded(
                                  child: Text(item, style: const TextStyle(fontSize: 15, height: 1.5, color: KzColors.text)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
