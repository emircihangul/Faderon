// Knob — çentikli döner düğme (antrenmanda ağırlık).
//
//   Knob(
//     value: weightKg,
//     onChanged: (v) => setState(() => weightKg = v),
//     step: 2.5, min: 0, max: 400,
//     recordFrom: prKg,            // üstü "REKOR BÖLGESİ" → LED yanar
//     unit: 'KG',
//     color: k.workout,
//   )
//
// - Parmakla düğmenin etrafında çevrilir; her [degreesPerStep] derecede bir
//   çentik = bir [step]. Her çentikte HapticFeedback.selectionClick().
// - Düğme sınırsız döner (değer bir açıya sabitlenmez); başlığın üstündeki
//   kanal renkli çizgi ve kabartmalar dönüşü gösterir.
// - Ekran okuyucu: artır/azalt bir çentik.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/konsol_tokens.dart';
import 'konsol_key.dart';

class Knob extends StatefulWidget {
  const Knob({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 500,
    this.step = 2.5,
    this.degreesPerStep = 15,
    this.size = 168,
    this.color,
    this.recordFrom,
    this.recordLabel = 'REKOR',
    this.unit,
    this.format,
    this.semanticLabel,
  }) : assert(step > 0),
       assert(max > min);

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final double step;

  /// Bir çentik için gereken dönüş (derece).
  final double degreesPerStep;
  final double size;
  final Color? color;

  /// Bu değerin üstü rekor bölgesi (LED + halka vurgu rengi).
  final double? recordFrom;

  /// Rekor LED'inin etiketi (çeviriyi çağıran verir).
  final String recordLabel;

  /// Değerin altındaki birim ("KG").
  final String? unit;

  /// Değer metni; verilmezse 82,5 gibi (gereksiz ",0" atılır).
  final String Function(double value)? format;
  final String? semanticLabel;

  /// Değeri adıma ve sınırlara oturtur (test edilebilir).
  static double snap(double v, {required double step, required double min, required double max}) {
    final steps = ((v - min) / step).round();
    final snapped = min + steps * step;
    // Kayan nokta artıklarını temizle (82.49999 → 82.5).
    final clean = double.parse(snapped.toStringAsFixed(4));
    return clean.clamp(min, max);
  }

  static String defaultFormat(double v, Locale locale) {
    final whole = v == v.roundToDouble();
    final s = whole ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return locale.languageCode == 'tr' ? s.replaceAll('.', ',') : s;
  }

  bool isRecord(double v) => recordFrom != null && v > recordFrom!;

  @override
  State<Knob> createState() => _KnobState();
}

class _KnobState extends State<Knob> {
  double _accDeg = 0; // çentiğe dönüşmemiş dönüş birikimi
  double? _lastAngle;
  late double _value;

  /// Başlığın çizim açısı (radyan) — her çentikte degreesPerStep kadar döner.
  double get _capAngle =>
      ((_value - widget.min) / widget.step) * widget.degreesPerStep * math.pi / 180 +
      _accDeg * math.pi / 180;

  @override
  void initState() {
    super.initState();
    _value = _snap(widget.value);
  }

  @override
  void didUpdateWidget(Knob oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_lastAngle == null) _value = _snap(widget.value);
  }

  double _snap(double v) =>
      Knob.snap(v, step: widget.step, min: widget.min, max: widget.max);

  double _angleOf(Offset local) {
    final c = Offset(widget.size / 2, widget.size / 2);
    return math.atan2(local.dy - c.dy, local.dx - c.dx);
  }

  void _start(Offset local) {
    _lastAngle = _angleOf(local);
    _accDeg = 0;
  }

  void _move(Offset local) {
    final a = _angleOf(local);
    if (_lastAngle == null) {
      _lastAngle = a;
      return;
    }
    var d = a - _lastAngle!;
    // -π..π aralığına sar (180° sınırını geçerken sıçramasın).
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    _lastAngle = a;

    _accDeg += d * 180 / math.pi;
    var changed = false;
    while (_accDeg.abs() >= widget.degreesPerStep) {
      final dir = _accDeg.sign;
      _accDeg -= dir * widget.degreesPerStep;
      final next = _snap(_value + dir * widget.step);
      if (next != _value) {
        _value = next;
        changed = true;
      } else {
        // Sınıra dayandı: daha fazla birikme olmasın.
        _accDeg = 0;
      }
    }
    if (changed) {
      HapticFeedback.selectionClick();
      widget.onChanged?.call(_value);
    }
    setState(() {});
  }

  void _end() {
    _lastAngle = null;
    setState(() => _accDeg = 0);
    widget.onChangeEnd?.call(_value);
  }

  void _nudge(int dir) {
    final next = _snap(_value + dir * widget.step);
    if (next == _value) return;
    setState(() => _value = next);
    HapticFeedback.selectionClick();
    widget.onChanged?.call(next);
    widget.onChangeEnd?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('en');
    final color = widget.color ?? k.accent;
    final record = widget.isRecord(_value);
    final text = widget.format?.call(_value) ?? Knob.defaultFormat(_value, locale);
    final interactive = widget.onChanged != null;
    String fmt(double v) {
      final t = widget.format?.call(v) ?? Knob.defaultFormat(v, locale);
      return widget.unit != null ? '$t ${widget.unit}' : t;
    }

    final dial = SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(widget.size),
            painter: _KnobPainter(
              angle: _capAngle,
              color: color,
              ringColor: record ? k.accent : k.line,
              tokens: k,
            ),
          ),
          // Değer — dönmez.
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: KonsolText.valueLarge.copyWith(color: k.ink)),
              if (widget.unit != null)
                Text(
                  konsolUpper(widget.unit!, locale),
                  style: KonsolText.label.copyWith(color: k.inkMuted),
                ),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      value: fmt(_value),
      increasedValue: interactive ? fmt(_snap(_value + widget.step)) : null,
      decreasedValue: interactive ? fmt(_snap(_value - widget.step)) : null,
      onIncrease: interactive ? () => _nudge(1) : null,
      onDecrease: interactive ? () => _nudge(-1) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.recordFrom != null)
            Padding(
              padding: const EdgeInsets.only(bottom: KonsolSpacing.s),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KonsolLed(on: record, color: k.accent),
                  const SizedBox(width: KonsolSpacing.xs + 2),
                  AnimatedDefaultTextStyle(
                    duration: KonsolMotion.fillColor,
                    style: KonsolText.label.copyWith(
                      color: record ? k.ink : k.inkMuted,
                    ),
                    child: Text(konsolUpper(widget.recordLabel, locale)),
                  ),
                ],
              ),
            ),
          if (!interactive)
            dial
          else
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => _start(d.localPosition),
              onPanUpdate: (d) => _move(d.localPosition),
              onPanEnd: (_) => _end(),
              onPanCancel: _end,
              child: dial,
            ),
        ],
      ),
    );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter({
    required this.angle,
    required this.color,
    required this.ringColor,
    required this.tokens,
  });

  final double angle;
  final Color color;
  final Color ringColor;
  final KonsolTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    // Dış halka: 48 ölçek çizgisi (sabit).
    final tick = Paint()
      ..color = ringColor
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 48; i++) {
      final a = i * 2 * math.pi / 48;
      final long = i % 4 == 0;
      final r1 = r - 1;
      final r0 = r - (long ? 9 : 5);
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * r0,
        c + Offset(math.cos(a), math.sin(a)) * r1,
        tick,
      );
    }

    // Başlık: düz gölge + yüzey + çizgi.
    final capR = r - 16;
    canvas.drawCircle(c + const Offset(0, 3), capR, Paint()..color = tokens.keyShadow);
    canvas.drawCircle(c, capR, Paint()..color = tokens.keySurface);
    canvas.drawCircle(
      c,
      capR - 0.5,
      Paint()
        ..color = tokens.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Dönen kısım: kenarda 24 kabartma + kanal renginde işaret.
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final grip = Paint()
      ..color = tokens.line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 24; i++) {
      final a = i * 2 * math.pi / 24;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(dir * (capR - 9), dir * (capR - 4), grip);
    }
    // İşaret: tepede (−90°).
    canvas.drawLine(
      Offset(0, -(capR - 4)),
      Offset(0, -(capR - 16)),
      Paint()
        ..color = color
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.angle != angle ||
      old.color != color ||
      old.ringColor != ringColor ||
      old.tokens != tokens;
}
