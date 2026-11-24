// SleepDial — 24 saatlik uyku kadranı.
//
// Halkada yatış → kalkış yayı (gece yarısını geçebilir), iki tutamak:
// yatış (içi boş) ve kalkış (dolu). Seçili tutamak büyük çizilir.
// Parmakla sürükleyince en yakın tutamak seçilir ve 5 dakikalık adımlarla
// döner (her adımda hafif tık). 00 üstte, saat yönünde.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/konsol/konsol_widgets.dart';

enum SleepHandle { bed, wake }

class SleepDial extends StatefulWidget {
  const SleepDial({
    super.key,
    required this.bed,
    required this.wake,
    required this.selected,
    required this.onSelect,
    required this.onChanged,
    this.size = 220,
    this.center,
    this.semanticLabel,
  });

  /// Günün dakikası (0..1439).
  final int bed;
  final int wake;
  final SleepHandle selected;
  final ValueChanged<SleepHandle> onSelect;
  final void Function(SleepHandle handle, int minutes) onChanged;
  final double size;

  /// Ortadaki içerik (süre, hedef farkı).
  final Widget? center;
  final String? semanticLabel;

  static const snapMinutes = 5;

  /// Dakika → açı (radyan; 00 üstte, saat yönünde).
  static double angleOf(int minutes) =>
      minutes / 1440 * 2 * math.pi - math.pi / 2;

  /// Kadranın içindeki nokta → en yakın 5 dakika.
  static int minutesAt(Offset local, double size) {
    final c = size / 2;
    final a = math.atan2(local.dy - c, local.dx - c) + math.pi / 2;
    final turn = (a % (2 * math.pi) + 2 * math.pi) % (2 * math.pi);
    final m = (turn / (2 * math.pi) * 1440 / snapMinutes).round() * snapMinutes;
    return m % 1440;
  }

  /// İki dakika arasındaki saat üstü mesafe (0..720).
  static int distance(int a, int b) {
    final d = (a - b).abs() % 1440;
    return math.min(d, 1440 - d);
  }

  @override
  State<SleepDial> createState() => _SleepDialState();
}

class _SleepDialState extends State<SleepDial> {
  SleepHandle? _dragging;

  void _start(Offset p) {
    final m = SleepDial.minutesAt(p, widget.size);
    final handle =
        SleepDial.distance(m, widget.bed) <= SleepDial.distance(m, widget.wake)
            ? SleepHandle.bed
            : SleepHandle.wake;
    _dragging = handle;
    if (handle != widget.selected) widget.onSelect(handle);
  }

  void _update(Offset p) {
    final handle = _dragging;
    if (handle == null) return;
    final m = SleepDial.minutesAt(p, widget.size);
    final current = handle == SleepHandle.bed ? widget.bed : widget.wake;
    if (m != current) {
      HapticFeedback.selectionClick();
      widget.onChanged(handle, m);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    return Semantics(
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (d) => _start(d.localPosition),
        onPanUpdate: (d) => _update(d.localPosition),
        onPanEnd: (_) => _dragging = null,
        onPanCancel: () => _dragging = null,
        child: SizedBox.square(
          dimension: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(widget.size),
                painter: _SleepDialPainter(
                  bed: widget.bed,
                  wake: widget.wake,
                  selected: widget.selected,
                  tokens: k,
                  labelStyle: KonsolText.label.copyWith(color: k.inkMuted),
                ),
              ),
              if (widget.center != null) widget.center!,
            ],
          ),
        ),
      ),
    );
  }
}

class _SleepDialPainter extends CustomPainter {
  _SleepDialPainter({
    required this.bed,
    required this.wake,
    required this.selected,
    required this.tokens,
    required this.labelStyle,
  });

  final int bed;
  final int wake;
  final SleepHandle selected;
  final KonsolTokens tokens;
  final TextStyle labelStyle;

  static const _ring = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 22; // kenarda saat etiketlerine yer
    final k = tokens;

    Offset at(double radius, double angle) =>
        c + Offset(math.cos(angle), math.sin(angle)) * radius;

    // Halka
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _ring
        ..color = k.ledOff,
    );

    // Uyku yayı
    final sweepMin = ((wake - bed) % 1440 + 1440) % 1440;
    if (sweepMin > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        SleepDial.angleOf(bed),
        sweepMin / 1440 * 2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _ring
          ..strokeCap = StrokeCap.round
          ..color = k.habits,
      );
    }

    // Saat çentikleri
    final tick = Paint()
      ..color = k.inkMuted
      ..strokeWidth = 1.2;
    for (var h = 0; h < 24; h++) {
      final a = SleepDial.angleOf(h * 60);
      final big = h % 6 == 0;
      canvas.drawLine(at(r - _ring / 2 - (big ? 9 : 5), a),
          at(r - _ring / 2 - 2, a), tick);
    }

    // 00 / 06 / 12 / 18
    for (final h in const [0, 6, 12, 18]) {
      final tp = TextPainter(
        text: TextSpan(text: h.toString().padLeft(2, '0'), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = at(r + _ring / 2 + 10, SleepDial.angleOf(h * 60));
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }

    // Tutamaklar
    void handle(int minutes, {required bool filled, required bool active}) {
      final p = at(r, SleepDial.angleOf(minutes));
      final radius = active ? 12.0 : 9.0;
      canvas.drawCircle(p, radius, Paint()..color = filled ? k.ink : k.keySurface);
      canvas.drawCircle(
        p,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = filled ? k.keySurface : k.ink,
      );
    }

    handle(bed, filled: false, active: selected == SleepHandle.bed);
    handle(wake, filled: true, active: selected == SleepHandle.wake);
  }

  @override
  bool shouldRepaint(_SleepDialPainter old) =>
      old.bed != bed ||
      old.wake != wake ||
      old.selected != selected ||
      old.tokens != tokens;
}
