// Fader — kanal sürgüsü (dikey).
//
//   Fader(
//     value: water / goal,            // 0..1 (1'i geçerse üstte durur)
//     target: 1,                      // hedef çentiği (isteğe bağlı)
//     color: k.water,
//     onChanged: (v) => ...,          // null → sadece gösterge
//   )
//
// - Değer dışarıdan değişince sürgü yaylanarak yeni yere gider
//   (700 ms, cubic(.34,1.56,.64,1)). Sürüklerken parmağı birebir izler.
// - `divisions` verilirse değer o kadar parçaya oturur; her çentikte tık
//   titreşimi.
// - Azaltılmış harekette yay kapanır, sürgü doğrudan yerine geçer.

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/konsol_tokens.dart';

class Fader extends StatefulWidget {
  const Fader({
    super.key,
    required this.value,
    this.onChanged,
    this.onChangeEnd,
    this.color,
    this.target,
    this.divisions,
    this.width = KonsolSizes.tapTarget,
    this.height = 160,
    this.semanticLabel,
    this.semanticValue,
  });

  /// 0..1. Aralık dışı değerler sınıra çekilir.
  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  /// Doluluk rengi; verilmezse ana vurgu.
  final Color? color;

  /// Hedef çentiği (0..1).
  final double? target;
  final int? divisions;
  final double width;
  final double height;

  final String? semanticLabel;

  /// Ekran okuyucu için değer metni ("1,2 / 2,5 L" gibi).
  final String? semanticValue;

  /// Sürgü başlığının yüksekliği.
  static const double thumbHeight = 18;

  /// Dokunulan noktadaki y konumunu 0..1 değere çevirir (test edilebilir).
  static double valueFromDy(double dy, double height, {int? divisions}) {
    const pad = thumbHeight / 2;
    final usable = height - 2 * pad;
    if (usable <= 0) return 0;
    var v = (1 - (dy - pad) / usable).clamp(0.0, 1.0);
    if (divisions != null && divisions > 0) {
      v = (v * divisions).round() / divisions;
    }
    return v;
  }

  @override
  State<Fader> createState() => _FaderState();
}

class _FaderState extends State<Fader> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late double _from;
  late double _to;
  double? _drag; // sürüklerken anlık değer

  double get _clampedValue => widget.value.clamp(0.0, 1.0);

  double get _display {
    if (_drag != null) return _drag!;
    final t = KonsolMotion.spring.transform(_ctrl.value);
    // Yay eğrisi hedefi biraz aşar; başlık yuvanın içinde kalsın diye sınırla.
    return lerpDouble(_from, _to, t)!.clamp(-0.06, 1.06);
  }

  @override
  void initState() {
    super.initState();
    _from = _to = _clampedValue;
    _ctrl = AnimationController(
      vsync: this,
      duration: KonsolMotion.springDuration,
      value: 1,
    )..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(Fader oldWidget) {
    super.didUpdateWidget(oldWidget);
    final v = _clampedValue;
    if (_drag == null && v != _to) {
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

  bool get _interactive => widget.onChanged != null;

  void _update(double dy) {
    final v = Fader.valueFromDy(dy, widget.height, divisions: widget.divisions);
    if (v == _drag) return;
    if (widget.divisions != null && _drag != null) {
      HapticFeedback.selectionClick();
    }
    setState(() => _drag = v);
    widget.onChanged?.call(v);
  }

  void _end() {
    final v = _drag;
    if (v == null) return;
    _ctrl.stop();
    _from = _to = v;
    _ctrl.value = 1;
    setState(() => _drag = null);
    widget.onChangeEnd?.call(v);
  }

  double get _semanticStep =>
      widget.divisions != null ? 1 / widget.divisions! : 0.05;

  static String _pct(double v) => '${(v.clamp(0.0, 1.0) * 100).round()}%';

  void _nudge(int dir) {
    final v = (_clampedValue + dir * _semanticStep).clamp(0.0, 1.0);
    widget.onChanged?.call(v);
    widget.onChangeEnd?.call(v);
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final paint = CustomPaint(
      size: Size(widget.width, widget.height),
      painter: _FaderPainter(
        value: _display,
        color: widget.color ?? k.accent,
        target: widget.target?.clamp(0.0, 1.0),
        tokens: k,
      ),
    );

    // increase/decrease eylemi varsa Flutter artınca/azalınca değerleri de ister.
    return Semantics(
      slider: true,
      label: widget.semanticLabel,
      value: widget.semanticValue ?? _pct(_clampedValue),
      increasedValue:
          _interactive ? _pct(_clampedValue + _semanticStep) : null,
      decreasedValue:
          _interactive ? _pct(_clampedValue - _semanticStep) : null,
      onIncrease: _interactive ? () => _nudge(1) : null,
      onDecrease: _interactive ? () => _nudge(-1) : null,
      child: !_interactive
          ? paint
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _update(d.localPosition.dy),
              onTapUp: (_) => _end(),
              onTapCancel: _end,
              onVerticalDragStart: (d) => _update(d.localPosition.dy),
              onVerticalDragUpdate: (d) => _update(d.localPosition.dy),
              onVerticalDragEnd: (_) => _end(),
              onVerticalDragCancel: _end,
              child: paint,
            ),
    );
  }
}

class _FaderPainter extends CustomPainter {
  _FaderPainter({
    required this.value,
    required this.color,
    required this.target,
    required this.tokens,
  });

  final double value;
  final Color color;
  final double? target;
  final KonsolTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = Fader.thumbHeight / 2;
    final usable = size.height - 2 * pad;
    final cx = size.width / 2;
    double yOf(double v) => pad + (1 - v) * usable;

    // Ölçek çizgileri (her %10, %50 uzun) — yuvanın solunda.
    final tick = Paint()
      ..color = tokens.line
      ..strokeWidth = 1;
    for (var i = 0; i <= 10; i++) {
      final y = yOf(i / 10).roundToDouble() + 0.5;
      final len = (i % 5 == 0) ? 8.0 : 4.0;
      canvas.drawLine(Offset(cx - 9 - len, y), Offset(cx - 9, y), tick);
    }

    // Yuva.
    const slotW = 6.0;
    final slot = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - slotW / 2, pad, cx + slotW / 2, size.height - pad),
      const Radius.circular(slotW / 2),
    );
    canvas.drawRRect(slot, Paint()..color = tokens.ledOff);

    // Doluluk (alttan başlığa kadar).
    final fillTop = yOf(value.clamp(0.0, 1.0));
    if (value > 0) {
      canvas.save();
      canvas.clipRRect(slot);
      canvas.drawRect(
        Rect.fromLTRB(cx - slotW / 2, fillTop, cx + slotW / 2, size.height),
        Paint()..color = color,
      );
      canvas.restore();
    }

    // Hedef çentiği — yuvanın sağında küçük üçgen.
    if (target != null) {
      final y = yOf(target!);
      final path = Path()
        ..moveTo(cx + 9, y)
        ..lineTo(cx + 15, y - 4)
        ..lineTo(cx + 15, y + 4)
        ..close();
      canvas.drawPath(path, Paint()..color = tokens.ink);
    }

    // Başlık: düz 2 px gölge + tuş yüzeyi + ortada kanal renginde çizgi.
    final thumbW = (size.width - 8).clamp(24.0, 40.0);
    final ty = yOf(value);
    final thumb = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, ty),
        width: thumbW,
        height: Fader.thumbHeight,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      thumb.shift(const Offset(0, 2)),
      Paint()..color = tokens.keyShadow,
    );
    canvas.drawRRect(thumb, Paint()..color = tokens.keySurface);
    canvas.drawRRect(
      thumb.deflate(0.5),
      Paint()
        ..color = tokens.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(cx - thumbW / 2 + 5, ty),
      Offset(cx + thumbW / 2 - 5, ty),
      Paint()
        ..color = color
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_FaderPainter old) =>
      old.value != value ||
      old.color != color ||
      old.target != target ||
      old.tokens != tokens;
}
