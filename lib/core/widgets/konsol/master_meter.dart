// MasterMeter — "Master · Denge" göstergesi: yarım daire ölçek + ibre.
//
//   MasterMeter(value: 0.63, color: k.accent)   // 0..1
//
// - Değer değişince ibre yaylanarak gider (900 ms, cubic(.34,1.56,.64,1)).
// - Azaltılmış harekette ibre doğrudan yerine geçer.

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';

class MasterMeter extends StatefulWidget {
  const MasterMeter({
    super.key,
    required this.value,
    this.color,
    this.width = 132,
    this.semanticLabel,
    this.semanticValue,
  });

  /// 0..1. Aralık dışı değerler sınıra çekilir.
  final double value;

  /// Dolu yay rengi; verilmezse ana vurgu.
  final Color? color;
  final double width;
  final String? semanticLabel;
  final String? semanticValue;

  /// Genişliğe göre yükseklik (yarım daire + göbek payı).
  static double heightFor(double width) => width / 2 + 10;

  @override
  State<MasterMeter> createState() => _MasterMeterState();
}

class _MasterMeterState extends State<MasterMeter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late double _from;
  late double _to;

  double get _clamped =>
      widget.value.isNaN ? 0 : widget.value.clamp(0.0, 1.0).toDouble();

  double get _display {
    final t = KonsolMotion.spring.transform(_ctrl.value);
    return lerpDouble(_from, _to, t)!.clamp(-0.04, 1.04);
  }

  @override
  void initState() {
    super.initState();
    _from = _to = _clamped;
    _ctrl = AnimationController(
      vsync: this,
      duration: KonsolMotion.needleDuration,
      value: 1,
    )..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(MasterMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final v = _clamped;
    if (v != _to) {
      _from = _display.clamp(0.0, 1.0);
      _to = v;
      if (KonsolMotion.reduced(context)) {
        _ctrl.value = 1;
      } else {
        _ctrl.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    return Semantics(
      label: widget.semanticLabel,
      value: widget.semanticValue ?? '${(_clamped * 100).round()}%',
      child: CustomPaint(
        size: Size(widget.width, MasterMeter.heightFor(widget.width)),
        painter: _MeterPainter(
          value: _display,
          fill: _to,
          color: widget.color ?? k.accent,
          tokens: k,
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  _MeterPainter({
    required this.value,
    required this.fill,
    required this.color,
    required this.tokens,
  });

  /// İbrenin anlık konumu (yay taşması dahil).
  final double value;

  /// Dolu yayın hedef değeri.
  final double fill;
  final Color color;
  final KonsolTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final r = size.width / 2 - 4;
    double angle(double v) => math.pi + v * math.pi;
    Offset at(double v, double radius) =>
        center + Offset(math.cos(angle(v)), math.sin(angle(v))) * radius;

    // Yay: sönük zemin + dolu kısım.
    final arcRect = Rect.fromCircle(center: center, radius: r - 6);
    final base = Paint()
      ..color = tokens.ledOff
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(arcRect, math.pi, math.pi, false, base);
    if (fill > 0) {
      canvas.drawArc(
          arcRect, math.pi, fill.clamp(0.0, 1.0) * math.pi, false,
          base..color = color);
    }

    // Ölçek: her %10, %50 ve uçlar uzun.
    final tick = Paint()
      ..color = tokens.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 10; i++) {
      final long = i % 5 == 0;
      canvas.drawLine(at(i / 10, r - 13), at(i / 10, r - (long ? 22 : 17)),
          tick..color = long ? tokens.inkMuted : tokens.line);
    }

    // İbre + göbek.
    canvas.drawLine(
      center,
      at(value, r - 4),
      Paint()
        ..color = tokens.ink
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center.translate(0, 2), 7, Paint()..color = tokens.keyShadow);
    canvas.drawCircle(center, 7, Paint()..color = tokens.keySurface);
    canvas.drawCircle(
      center,
      6.5,
      Paint()
        ..color = tokens.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawCircle(center, 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.value != value ||
      old.fill != fill ||
      old.color != color ||
      old.tokens != tokens;
}
