// SPDX-License-Identifier: AGPL-3.0-only
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kzplay/core/play_settings.dart';
import 'package:kzplay/l10n/l10n.dart';
import 'package:kzplay/ui/virtual_pad.dart';

void main() {
  // logical landscape sizes: Fold inner (near-square), Fold cover, typical phone, tablet
  const sizes = [Size(1088, 821), Size(877, 555), Size(915, 412), Size(1280, 800)];
  for (final size in sizes) {
    testWidgets('virtual pad controls do not overlap at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: VirtualPad(onChanged: (_) {}, layout: PadLayout()))));
      final controls = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_PadButton' || w.runtimeType.toString() == '_Stick');
      final rects = controls.evaluate().map((e) => tester.getRect(find.byWidget(e.widget))).toList();
      expect(rects.length, 18); // 4 shoulders, 4 d-pad, 4 face, 2 sticks, touchpad, share, PS, options
      final screen = Offset.zero & size;
      for (var i = 0; i < rects.length; i++) {
        expect(screen.contains(rects[i].topLeft) && screen.contains(rects[i].bottomRight - const Offset(0.01, 0.01)), true,
            reason: 'control $i off screen: ${rects[i]}');
        for (var j = i + 1; j < rects.length; j++) {
          final ov = rects[i].intersect(rects[j]);
          expect(ov.width > 0.5 && ov.height > 0.5, false, reason: 'overlap $i ${rects[i]} vs $j ${rects[j]}');
        }
      }
    });
  }
}
