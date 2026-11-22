// LedLadder — LED merdiveni / segment çubuğu.
//
//   LedLadder(value: 0.7, color: k.water, length: 120)            // dikey, 10 LED
//   LedLadder(value: kcal / goal, count: 24, axis: Axis.horizontal,
//             color: k.nutrition, hotFrom: 1.0)                   // kalori çubuğu
//   LedLadder(value: w / max, hotFrom: pr / max, hotColor: k.accent) // REKOR BÖLGESİ
//
// - Değer değişince LED'ler sırayla yanar/söner (30 ms aralık, 220 ms renk).
// - `pulseLast` → en son yanan LED nabız atar (1,6 s). Azaltılmış harekette
//   kademe ve nabız kapanır, renk geçişi kalır.

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';

class LedLadder extends StatefulWidget {
  const LedLadder({
    super.key,
    required this.value,
    this.count = 10,
    this.color,
    this.axis = Axis.vertical,
    this.length,
    this.thickness = 6,
    this.gap = 3,
    this.hotFrom,
    this.hotColor,
    this.pulseLast = false,
    this.semanticLabel,
  }) : assert(count > 0);

  /// 0..1.
  final double value;
  final int count;
  final Color? color;

  /// Dikeyde aşağıdan yukarı, yatayda soldan sağa (RTL'de sağdan sola) dolar.
  final Axis axis;

  /// Ana eksendeki toplam boy. Verilmezse bulunduğu alanı doldurur
  /// (o zaman sınırlı bir alan içinde olmalı).
  final double? length;

  /// Çapraz eksendeki kalınlık.
  final double thickness;
  final double gap;

  /// Bu orandan (0..1) sonraki LED'ler [hotColor] ile yanar.
  final double? hotFrom;
  final Color? hotColor;
  final bool pulseLast;
  final String? semanticLabel;

  /// Kaç LED yanar? (0 → hiç, değer > 0 ise en az 1.)
  static int litCount(double value, int count) {
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    if (v <= 0) return 0;
    return (v * count).round().clamp(1, count);
  }

  /// [hotFrom] oranından sonraki ilk LED'in sırası.
  static int hotIndex(double hotFrom, int count) =>
      (hotFrom.clamp(0.0, 1.0) * count).round();

  @override
  State<LedLadder> createState() => _LedLadderState();
}

class _LedLadderState extends State<LedLadder> with TickerProviderStateMixin {
  late final AnimationController _fill;
  AnimationController? _pulse;
  late int _fromLit;
  late int _toLit;

  @override
  void initState() {
    super.initState();
    _fromLit = _toLit = LedLadder.litCount(widget.value, widget.count);
    _fill = AnimationController(vsync: this, value: 1)
      ..addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(LedLadder oldWidget) {
    super.didUpdateWidget(oldWidget);
    final lit = LedLadder.litCount(widget.value, widget.count);
    if (widget.count != oldWidget.count) {
      _fromLit = _toLit = lit;
      _fill.value = 1;
    } else if (lit != _toLit) {
      _fromLit = _currentLitApprox();
      _toLit = lit;
      final steps = (_toLit - _fromLit).abs();
      if (KonsolMotion.reduced(context) || steps == 0) {
        _fromLit = _toLit;
        _fill.value = 1;
      } else {
        _fill.duration =
            KonsolMotion.fillStagger * (steps - 1) + KonsolMotion.fillColor;
        _fill.forward(from: 0);
      }
    }
    _syncPulse();
  }

  /// Animasyon yarıda kesilirse kaldığı yere en yakın LED sayısı.
  int _currentLitApprox() {
    if (_fill.value >= 1) return _toLit;
    final steps = (_toLit - _fromLit).abs();
    final done = (steps * _fill.value).floor();
    return _fromLit + (_toLit > _fromLit ? done : -done);
  }

  void _syncPulse() {
    final want = widget.pulseLast && !KonsolMotion.reduced(context);
    if (want && _pulse == null) {
      _pulse = AnimationController(
        vsync: this,
        duration: KonsolMotion.pulseCycle ~/ 2,
      )
        ..addListener(() => setState(() {}))
        ..repeat(reverse: true);
    } else if (!want && _pulse != null) {
      _pulse!.dispose();
      _pulse = null;
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    _pulse?.dispose();
    super.dispose();
  }

  /// i. LED'in "yanıklık" oranı (0 sönük, 1 yanık).
  double _onAmount(int i) {
    final lo = _fromLit < _toLit ? _fromLit : _toLit;
    final hi = _fromLit < _toLit ? _toLit : _fromLit;
    if (i < lo) return 1;
    if (i >= hi) return 0;
    // Değişen LED: yanarken aşağıdan yukarı, sönerken yukarıdan aşağı sırayla.
    final rising = _toLit > _fromLit;
    final order = rising ? i - lo : hi - 1 - i;
    final total = _fill.duration?.inMicroseconds ?? 1;
    final start = (KonsolMotion.fillStagger * order).inMicroseconds / total;
    final end = start + KonsolMotion.fillColor.inMicroseconds / total;
    final t = ((_fill.value - start) / (end - start)).clamp(0.0, 1.0);
    final eased = Curves.easeOut.transform(t);
    return rising ? eased : 1 - eased;
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final base = widget.color ?? k.accent;
    final hot = widget.hotColor ?? k.accent;
    final hotStart = widget.hotFrom == null
        ? widget.count
        : LedLadder.hotIndex(widget.hotFrom!, widget.count);
    final vertical = widget.axis == Axis.vertical;
    final pulseOn = _pulse != null && _fill.value >= 1 && _toLit > 0;

    final segments = <Widget>[];
    for (var i = 0; i < widget.count; i++) {
      final onColor = i >= hotStart ? hot : base;
      var c = Color.lerp(k.ledOff, onColor, _onAmount(i))!;
      if (pulseOn && i == _toLit - 1) {
        final a = 0.55 + 0.45 * Curves.easeInOut.transform(_pulse!.value);
        c = Color.lerp(k.ledOff, onColor, a)!;
      }
      if (i > 0) {
        segments.add(SizedBox(
          width: vertical ? 0 : widget.gap,
          height: vertical ? widget.gap : 0,
        ));
      }
      segments.add(Expanded(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(2),
          ),
          child: const SizedBox.expand(),
        ),
      ));
    }

    final flex = Flex(
      direction: widget.axis,
      verticalDirection:
          vertical ? VerticalDirection.up : VerticalDirection.down,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: segments,
    );

    return Semantics(
      label: widget.semanticLabel,
      value: '${(widget.value.clamp(0.0, 1.0) * 100).round()}%',
      child: SizedBox(
        width: vertical ? widget.thickness : widget.length,
        height: vertical ? widget.length : widget.thickness,
        child: flex,
      ),
    );
  }
}
