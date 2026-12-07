import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../main.dart' show KzColors;
import 'coach_mark.dart';

/// 설정 > 사용법. 언제든 다시 볼 수 있는 조작 안내 + 처음 안내 다시 보기.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // iOS에는 스크린샷·녹화·방금 30초·제스처·홈 위젯이 없다 → 그 줄은 빼고 보여 준다.
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    String drop(String body, List<int> lines) {
      if (!ios) return body;
      final all = body.split('\n');
      return [for (var i = 0; i < all.length; i++) if (!lines.contains(i)) all[i]].join('\n');
    }
    final sections = [
      (Icons.link_rounded, l.guideConnectTitle, l.guideConnectBody),
      (Icons.touch_app_outlined, l.guidePlayTitle, drop(l.guidePlayBody, const [2, 3])),
      (Icons.sports_esports_outlined, l.guidePadTitle, l.guidePadBody),
      (Icons.auto_awesome_outlined, l.guideExtrasTitle, drop(l.guideExtrasBody, const [0, 2])),
      (Icons.help_outline_rounded, l.guideTroubleTitle, l.guideTroubleBody),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.guide)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final s in sections) ...[
            _Section(icon: s.$1, title: s.$2, body: s.$3),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: KzColors.text,
              side: const BorderSide(color: KzColors.line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.replay_rounded, size: 20),
            label: Text(l.guideReplay, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(context);
              await CoachFlags.resetAll();
              nav.popUntil((r) => r.isFirst); // 홈으로 — 홈이 안내를 다시 띄운다
              messenger.showSnackBar(SnackBar(content: Text(l.guideReplayDone, style: const TextStyle(fontSize: 14))));
            },
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title, body;

  @override
  Widget build(BuildContext context) {
    final lines = body.split('\n').map((s) => s.replaceFirst(RegExp(r'^•\s*'), '')).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(color: KzColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: const Color(0xFF262930), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 19, color: KzColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: KzColors.text))),
            ],
          ),
          const SizedBox(height: 12),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(top: 9, right: 10, left: 4),
                    decoration: const BoxDecoration(color: Color(0xFF7A808A), shape: BoxShape.circle),
                  ),
                  Expanded(child: Text(line, style: const TextStyle(fontSize: 15, height: 1.5, color: KzColors.text))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
