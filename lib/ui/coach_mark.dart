import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import '../main.dart' show KzColors;

/// 코치 마크 한 단계. [target]이 있으면 그 위젯 둘레를 밝게 뚫고 옆에 말풍선,
/// 없으면 가운데 카드(제스처 설명처럼 가리킬 곳이 없는 것).
class CoachStep {
  const CoachStep({this.target, this.icon, required this.title, required this.body});
  final GlobalKey? target;
  final IconData? icon;
  final String title, body;
}

/// 처음 한 번만 보여 주는 안내. 설정 > 사용법에서 [resetAll]로 다시 볼 수 있다.
class CoachFlags {
  CoachFlags._();
  static const home = 'coach_home_v1', stream = 'coach_stream_v1';

  /// 다시 보기를 누르면 늘어난다 — 홈이 듣고 안내를 다시 띄운다.
  static final replay = ValueNotifier<int>(0);

  static Future<bool> seen(String key) async {
    try {
      return (await SharedPreferences.getInstance()).getBool(key) ?? false;
    } catch (_) {
      return true; // 저장소가 안 되면 매번 띄우지 않는다
    }
  }

  static Future<void> markSeen(String key) async {
    try {
      await (await SharedPreferences.getInstance()).setBool(key, true);
    } catch (_) {}
  }

  static Future<void> resetAll() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(home);
      await p.remove(stream);
    } catch (_) {}
    replay.value++;
  }
}

/// [flag]를 아직 안 봤으면 안내를 띄우고 본 것으로 적는다.
Future<void> showCoachOnce(BuildContext context, String flag, List<CoachStep> steps) async {
  if (await CoachFlags.seen(flag)) return;
  if (!context.mounted) return;
  await CoachFlags.markSeen(flag);
  if (!context.mounted) return;
  await showCoachMarks(context, steps);
}

Future<void> showCoachMarks(BuildContext context, List<CoachStep> steps) {
  return Navigator.of(context).push(PageRouteBuilder<void>(
    opaque: false,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (_, _, _) => _CoachOverlay(steps: steps),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ));
}

class _CoachOverlay extends StatefulWidget {
  const _CoachOverlay({required this.steps});
  final List<CoachStep> steps;

  @override
  State<_CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<_CoachOverlay> {
  int _i = 0;

  Rect? _rectOf(GlobalKey? key) {
    final box = key?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _next() {
    if (_i < widget.steps.length - 1) {
      setState(() => _i++);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final step = widget.steps[_i];
    final last = _i == widget.steps.length - 1;
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final rect = _rectOf(step.target)?.inflate(6);

    final card = _Bubble(
      step: step,
      index: _i,
      count: widget.steps.length,
      nextLabel: last ? l.coachDone : l.coachNext,
      skipLabel: last ? null : l.coachSkip,
      onNext: _next,
      onSkip: () => Navigator.of(context).pop(),
    );

    const maxW = 340.0;
    Widget placed;
    if (rect == null) {
      placed = Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxW), child: card));
    } else {
      // 대상이 화면 위쪽이면 아래에, 아래쪽이면 위에. 가로는 대상 가운데에 맞추되 화면 안으로.
      final below = rect.center.dy < size.height / 2;
      final w = (size.width - 32).clamp(0.0, maxW);
      final left = (rect.center.dx - w / 2).clamp(16.0, size.width - 16 - w);
      placed = Positioned(
        left: left,
        width: w,
        top: below ? rect.bottom + 14 : null,
        bottom: below ? null : size.height - rect.top + 14,
        child: card,
      );
    }

    return PopScope(
      canPop: false,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {}, // 뒤 화면이 눌리지 않게
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _HolePainter(rect))),
            if (rect != null)
              Positioned.fromRect(
                rect: rect,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: KzColors.accent, width: 2),
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: Padding(padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom), child: Stack(children: [placed])),
            ),
          ],
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.hole);
  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Path()..addRect(Offset.zero & size);
    final path = hole == null
        ? bg
        : Path.combine(PathOperation.difference, bg, Path()..addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(14))));
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: 0.72));
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.step,
    required this.index,
    required this.count,
    required this.nextLabel,
    required this.skipLabel,
    required this.onNext,
    required this.onSkip,
  });
  final CoachStep step;
  final int index, count;
  final String nextLabel;
  final String? skipLabel;
  final VoidCallback onNext, onSkip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KzColors.surface,
      borderRadius: BorderRadius.circular(18),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (step.icon != null) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: const Color(0xFF262930), borderRadius: BorderRadius.circular(14)),
                child: Icon(step.icon, size: 26, color: KzColors.accent),
              ),
              const SizedBox(height: 14),
            ],
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(step.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KzColors.text)),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(step.body, style: const TextStyle(fontSize: 15, height: 1.5, color: KzColors.sub)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                // 진행 점
                for (var i = 0; i < count; i++)
                  Container(
                    width: i == index ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: i == index ? KzColors.accent : const Color(0xFF3A3D45),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                const Spacer(),
                if (skipLabel != null)
                  TextButton(
                    onPressed: onSkip,
                    child: Text(skipLabel!, style: const TextStyle(fontSize: 14, color: KzColors.sub)),
                  ),
                TextButton(
                  onPressed: onNext,
                  child: Text(nextLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: KzColors.accent)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
