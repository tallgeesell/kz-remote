// SPDX-License-Identifier: AGPL-3.0-only
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/play_settings.dart';
import '../core/remote.dart';
import '../l10n/l10n.dart';
import '../main.dart' show KzColors;

/// On-screen DualShock-style pad. Reports a full [PadState] on every change.
///
/// [layout] moves/resizes each part (saved per device). With [editing] the parts don't send input:
/// drag to move, tap to select, and [onSelect] reports the selected part id.
class VirtualPad extends StatefulWidget {
  const VirtualPad({
    super.key,
    required this.onChanged,
    required this.layout,
    this.editing = false,
    this.selected,
    this.onSelect,
    this.onLayoutChanged,
  });
  final ValueChanged<PadState> onChanged;
  final PadLayout layout;
  final bool editing;
  final String? selected;
  final ValueChanged<String?>? onSelect;
  final VoidCallback? onLayoutChanged;

  /// 편집 화면에 보여 줄 이름.
  static String name(BuildContext context, String id) {
    final l = context.l10n;
    return switch (id) {
      'dpad' => l.padDpad,
      'face' => '△○✕□',
      'lstick' => l.padLeftStick,
      'rstick' => l.padRightStick,
      'touchpad' => l.padTouchpad,
      'share' => l.padShare,
      'options' => l.padOptions,
      _ => id.toUpperCase(),
    };
  }

  @override
  State<VirtualPad> createState() => _VirtualPadState();
}

class _VirtualPadState extends State<VirtualPad> {
  final _s = PadState();

  void _button(int bit, bool down) {
    final before = _s.buttons;
    _s.buttons = down ? (_s.buttons | bit) : (_s.buttons & ~bit);
    if (before != _s.buttons) widget.onChanged(_s);
  }

  void _trigger(bool left, bool down) {
    if (left) {
      _s.l2 = down ? 255 : 0;
    } else {
      _s.r2 = down ? 255 : 0;
    }
    widget.onChanged(_s);
  }

  void _stick(bool left, int x, int y) {
    if (left) {
      _s.lx = x;
      _s.ly = y;
    } else {
      _s.rx = x;
      _s.ry = y;
    }
    widget.onChanged(_s);
  }

  /// Default rects (in px) for each part, before the user's tweaks.
  Map<String, Rect> _defaults(double w, double h, double u) {
    final clusterTop = math.max(u * 2.6, (h - u * 3) / 2);
    final rowW = u * (1.36 + 0.4 + 0.9 + 0.4 + 1.36);
    final rowX = (w - rowW) / 2;
    return {
      'l2': Rect.fromLTWH(u * 0.4, u * 0.3, u * 1.7, u),
      'l1': Rect.fromLTWH(u * 0.4, u * 1.45, u * 1.7, u),
      'r2': Rect.fromLTWH(w - u * 0.4 - u * 1.7, u * 0.3, u * 1.7, u),
      'r1': Rect.fromLTWH(w - u * 0.4 - u * 1.7, u * 1.45, u * 1.7, u),
      'dpad': Rect.fromLTWH(u * 0.6, clusterTop, u * 3, u * 3),
      'face': Rect.fromLTWH(w - u * 0.6 - u * 3, clusterTop, u * 3, u * 3),
      'lstick': Rect.fromLTWH(u * 3.8, h - u * 0.2 - u * 2.2, u * 2.2, u * 2.2),
      'rstick': Rect.fromLTWH(w - u * 3.8 - u * 2.2, h - u * 0.2 - u * 2.2, u * 2.2, u * 2.2),
      'touchpad': Rect.fromLTWH((w - u * 2.08) / 2, u * 0.3, u * 2.08, u * 0.8),
      'share': Rect.fromLTWH(rowX, u * 1.35, u * 1.36, u * 0.8),
      'ps': Rect.fromLTWH(rowX + u * 1.76, u * 1.3, u * 0.9, u * 0.9),
      'options': Rect.fromLTWH(rowX + u * 3.06, u * 1.35, u * 1.36, u * 0.8),
    };
  }

  /// The part itself, drawn for unit [eu] (= base unit × the part's scale).
  Widget _part(String id, double eu) {
    Widget btn(String label, int bit, {double size = 1, bool wide = false}) =>
        _PadButton(label: label, size: eu * size, wide: wide, onChange: (d) => _button(bit, d));
    Widget cluster(List<(String, int)> b) => SizedBox(
          width: eu * 3,
          height: eu * 3,
          child: Stack(children: [
            Positioned(left: eu, top: 0, child: btn(b[0].$1, b[0].$2)),
            Positioned(left: eu, bottom: 0, child: btn(b[1].$1, b[1].$2)),
            Positioned(left: 0, top: eu, child: btn(b[2].$1, b[2].$2)),
            Positioned(right: 0, top: eu, child: btn(b[3].$1, b[3].$2)),
          ]),
        );
    return switch (id) {
      'l2' => _PadButton(label: 'L2', size: eu, wide: true, onChange: (d) => _trigger(true, d)),
      'l1' => btn('L1', PadState.l1, wide: true),
      'r2' => _PadButton(label: 'R2', size: eu, wide: true, onChange: (d) => _trigger(false, d)),
      'r1' => btn('R1', PadState.r1, wide: true),
      'dpad' => cluster([('▲', PadState.up), ('▼', PadState.down), ('◀', PadState.left), ('▶', PadState.right)]),
      'face' => cluster([('△', PadState.triangle), ('✕', PadState.cross), ('□', PadState.square), ('○', PadState.circle)]),
      'lstick' => _Stick(size: eu * 2.2, onMove: (x, y) => _stick(true, x, y), onPress: (d) => _button(PadState.l3, d)),
      'rstick' => _Stick(size: eu * 2.2, onMove: (x, y) => _stick(false, x, y), onPress: (d) => _button(PadState.r3, d)),
      'touchpad' => _PadButton(label: context.l10n.padTouchpad, size: eu * 0.8, wide: true, extraWide: true, onChange: (d) => _button(PadState.touchpad, d)),
      'share' => _PadButton(label: context.l10n.padShare, size: eu * 0.8, wide: true, onChange: (d) => _button(PadState.share, d)),
      'ps' => _PadButton(label: 'PS', size: eu * 0.9, onChange: (d) => _button(PadState.ps, d)),
      'options' => _PadButton(label: context.l10n.padOptions, size: eu * 0.8, wide: true, onChange: (d) => _button(PadState.options, d)),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      final u = math.min(h / 6.2, w / 12); // base unit
      final defaults = _defaults(w, h, u);
      final children = <Widget>[];
      for (final e in defaults.entries) {
        final t = widget.layout.items[e.key];
        final scale = t?.scale ?? 1;
        final r = e.value;
        final center = r.center.translate((t?.dx ?? 0) * w, (t?.dy ?? 0) * h);
        final size = r.size * scale;
        Widget part = _part(e.key, u * scale);
        if (widget.editing) {
          final sel = widget.selected == e.key;
          part = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => widget.onSelect?.call(e.key),
            onPanStart: (_) => widget.onSelect?.call(e.key),
            onPanUpdate: (d) {
              final tw = widget.layout.of(e.key);
              tw.dx += d.delta.dx / w;
              tw.dy += d.delta.dy / h;
              widget.onLayoutChanged?.call();
            },
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: sel ? KzColors.accent : Colors.white24, width: sel ? 2 : 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: AbsorbPointer(child: part),
            ),
          );
        }
        children.add(Positioned(
          left: center.dx - size.width / 2,
          top: center.dy - size.height / 2,
          width: size.width,
          height: size.height,
          child: Center(child: part),
        ));
      }
      final stack = Stack(clipBehavior: Clip.none, children: children);
      final o = widget.layout.opacity.clamp(0.2, 1.0);
      return o >= 0.999 ? stack : Opacity(opacity: o, child: stack);
    });
  }
}

class _PadButton extends StatefulWidget {
  const _PadButton({required this.label, required this.size, required this.onChange, this.wide = false, this.extraWide = false});
  final String label;
  final double size;
  final ValueChanged<bool> onChange;
  final bool wide;
  final bool extraWide;

  @override
  State<_PadButton> createState() => _PadButtonState();
}

class _PadButtonState extends State<_PadButton> {
  final _pointers = <int>{};

  void _set(int pointer, bool down) {
    final was = _pointers.isNotEmpty;
    down ? _pointers.add(pointer) : _pointers.remove(pointer);
    final now = _pointers.isNotEmpty;
    if (was != now) {
      widget.onChange(now);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    final w = widget.extraWide ? widget.size * 2.6 : (widget.wide ? widget.size * 1.7 : widget.size);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => _set(e.pointer, true),
      onPointerUp: (e) => _set(e.pointer, false),
      onPointerCancel: (e) => _set(e.pointer, false),
      child: Container(
        width: w,
        height: widget.size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: pressed ? 0.35 : 0.10),
          borderRadius: BorderRadius.circular(widget.wide ? widget.size * 0.3 : widget.size / 2),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.2),
        ),
        child: Text(
          widget.label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: math.max(14, widget.size * 0.36),
            color: Colors.white.withValues(alpha: 0.85),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Stick extends StatefulWidget {
  const _Stick({required this.size, required this.onMove, required this.onPress});
  final double size;
  final void Function(int x, int y) onMove;
  final ValueChanged<bool> onPress;

  @override
  State<_Stick> createState() => _StickState();
}

class _StickState extends State<_Stick> {
  int? _pointer;
  Offset _knob = Offset.zero; // -1..1
  DateTime? _lastTap;

  void _update(Offset local) {
    final r = widget.size / 2;
    var v = (local - Offset(r, r)) / r;
    if (v.distance > 1) v = v / v.distance;
    setState(() => _knob = v);
    widget.onMove((v.dx * 32767).round(), (v.dy * 32767).round());
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.size / 2;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (_pointer != null) return;
        _pointer = e.pointer;
        // double tap = stick click (L3/R3)
        final now = DateTime.now();
        if (_lastTap != null && now.difference(_lastTap!) < const Duration(milliseconds: 280)) {
          widget.onPress(true);
        }
        _lastTap = now;
        _update(e.localPosition);
      },
      onPointerMove: (e) {
        if (e.pointer == _pointer) _update(e.localPosition);
      },
      onPointerUp: (e) => _release(e.pointer),
      onPointerCancel: (e) => _release(e.pointer),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.06),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.2),
            ),
          ),
          Positioned(
            left: r - r * 0.4 + _knob.dx * r * 0.6,
            top: r - r * 0.4 + _knob.dy * r * 0.6,
            child: Container(
              width: r * 0.8,
              height: r * 0.8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.35)),
            ),
          ),
        ]),
      ),
    );
  }

  void _release(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    setState(() => _knob = Offset.zero);
    widget.onMove(0, 0);
    widget.onPress(false);
  }
}
