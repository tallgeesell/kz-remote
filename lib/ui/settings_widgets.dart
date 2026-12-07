import 'package:flutter/material.dart';

import '../main.dart' show KzColors;

/// 설정 계열 화면이 같이 쓰는 모양: 묶음 카드 + 줄.
class KzSettingsGroup extends StatelessWidget {
  const KzSettingsGroup({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Padding(padding: EdgeInsets.only(left: 62), child: Divider(height: 1, thickness: 1, color: KzColors.line)));
      rows.add(children[i]);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(title!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: KzColors.sub)),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Material(color: KzColors.surface, child: Column(children: rows)),
          ),
        ],
      ),
    );
  }
}

class KzSettingsTile extends StatelessWidget {
  const KzSettingsTile({super.key, required this.icon, required this.title, this.subtitle, this.value, this.onTap});
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value; // 오른쪽에 보이는 현재 값
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: const Color(0xFF262930), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 19, color: KzColors.text),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: KzColors.text)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: const TextStyle(fontSize: 14, height: 1.35, color: KzColors.sub)),
                    ],
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: Text(value!, style: const TextStyle(fontSize: 14, color: KzColors.sub), overflow: TextOverflow.ellipsis),
                ),
              ],
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFF5C616B)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 둥근 앱 아이콘(살짝 그림자).
class KzAppIcon extends StatelessWidget {
  const KzAppIcon({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(size * 0.235);
    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: size * 0.25, offset: Offset(0, size * 0.08))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Image.asset('assets/icon/kzplay_icon_256.png', width: size, height: size),
      ),
    );
  }
}
