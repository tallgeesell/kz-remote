// SPDX-License-Identifier: AGPL-3.0-only
import 'dart:async';

import 'package:flutter/material.dart';

import '../core/remote.dart';
import '../l10n/l10n.dart';
import '../main.dart';

/// Shows exactly what the app would send to the console for each controller input.
class PadTestScreen extends StatefulWidget {
  const PadTestScreen({super.key});

  @override
  State<PadTestScreen> createState() => _PadTestScreenState();
}

class _PadTestScreenState extends State<PadTestScreen> {
  StreamSubscription<Map<String, dynamic>>? _sub;
  int _buttons = 0, _l2 = 0, _r2 = 0, _lx = 0, _ly = 0, _rx = 0, _ry = 0;
  String? _device;
  bool _swap = false;
  final _log = <String>[];

  @override
  void initState() {
    super.initState();
    _sub = GamepadChannel.rawEvents.listen((m) {
      setState(() {
        _buttons = m['buttons'] as int;
        _l2 = m['l2'] as int;
        _r2 = m['r2'] as int;
        _lx = m['lx'] as int;
        _ly = m['ly'] as int;
        _rx = m['rx'] as int;
        _ry = m['ry'] as int;
        _device = m['device'] as String? ?? _device;
        _swap = m['swap'] == true;
        final raw = m['raw'] as String?;
        if (raw != null) {
          _log.insert(0, raw);
          if (_log.length > 8) _log.removeLast();
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  bool _on(int bit) => _buttons & bit != 0;

  Widget _btn(String label, int bit, {double w = 56, bool? lit}) {
    final on = lit ?? _on(bit);
    return Container(
      width: w,
      height: 44,
      margin: const EdgeInsets.all(4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? KzColors.accent : KzColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: on ? KzColors.accent : KzColors.line),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: on ? Colors.black : KzColors.text)),
    );
  }

  Widget _trigger(String label, int v) => Container(
        width: 120,
        margin: const EdgeInsets.all(4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$label  $v', style: const TextStyle(fontSize: 14, color: KzColors.sub)),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: v / 255,
              minHeight: 10,
              backgroundColor: KzColors.surface,
              color: KzColors.accent,
            ),
          ),
        ]),
      );

  Widget _stick(String label, int x, int y, int bit) => Column(children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: KzColors.surface,
            border: Border.all(color: _on(bit) ? KzColors.accent : KzColors.line, width: 2),
          ),
          child: Align(
            alignment: Alignment(x / 32767, y / 32767),
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: KzColors.text),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: KzColors.sub)),
      ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.controllerTest)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_device == null ? context.l10n.padTestPrompt : context.l10n.padTestConnected(_device!),
              style: const TextStyle(fontSize: 15)),
          if (_device != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_swap ? context.l10n.padTestSwapped : context.l10n.padTestStraight,
                  style: const TextStyle(fontSize: 14, color: KzColors.sub)),
            ),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [_btn('L2', 0, lit: _l2 > 0), _btn('L1', PadState.l1)]),
              _trigger('L2', _l2),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [_btn('R1', PadState.r1), _btn('R2', 0, lit: _r2 > 0)]),
              _trigger('R2', _r2),
            ]),
          ]),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.spaceAround, spacing: 24, runSpacing: 12, children: [
            Column(children: [
              _btn('↑', PadState.up),
              Row(mainAxisSize: MainAxisSize.min, children: [_btn('←', PadState.left), const SizedBox(width: 56), _btn('→', PadState.right)]),
              _btn('↓', PadState.down),
            ]),
            Column(children: [
              _btn('△', PadState.triangle),
              Row(mainAxisSize: MainAxisSize.min, children: [_btn('□', PadState.square), const SizedBox(width: 56), _btn('○', PadState.circle)]),
              _btn('✕', PadState.cross),
            ]),
          ]),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.center, children: [
            _btn(context.l10n.padShare, PadState.share, w: 72),
            _btn('PS', PadState.ps),
            _btn(context.l10n.padOptions, PadState.options, w: 72),
            _btn(context.l10n.padTouchpad, PadState.touchpad, w: 96),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _stick(context.l10n.padStickLeftL3, _lx, _ly, PadState.l3),
            _stick(context.l10n.padStickRightR3, _rx, _ry, PadState.r3),
          ]),
          const SizedBox(height: 20),
          Text(context.l10n.padTestRaw, style: TextStyle(fontSize: 14, color: KzColors.sub)),
          const SizedBox(height: 6),
          for (final l in _log) Text(l, style: const TextStyle(fontSize: 14, fontFamily: 'monospace')),
        ],
      ),
    );
  }
}
