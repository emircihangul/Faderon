// LcdTicker — siyah LCD şerit (durum, günün sözü, seri, haberler).
//
//   LcdTicker(text: 'SERİ 12 GÜN · GÜNÜN SÖZÜ: ...')
//   LcdTicker(text: 'DİNLENME 01:30', leading: 'CH1')   // sığıyorsa sabit durur
//
// - Metin sığmıyorsa 40 px/s hızla sola akar, sonsuz döngü (iki kopya arka arkaya).
// - Sığıyorsa ya da azaltılmış hareket açıksa sabit durur (sığmayan kısım "…").
// - Metni büyük harfe çağıran çevirir ([konsolUpper]); LCD'ye ne verilirse o yazılır.

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../app/konsol_tokens.dart';

class LcdTicker extends StatefulWidget {
  const LcdTicker({
    super.key,
    required this.text,
    this.leading,
    this.trailing,
    this.height = 32,
    this.gap = 56,
    this.speed = KonsolMotion.tickerSpeed,
  });

  final String text;

  /// Solda sabit duran kısa etiket ("CH1", "LCD").
  final String? leading;

  /// Sağda sabit duran kısa değer ("01:30").
  final String? trailing;
  final double height;

  /// Döngüde iki kopya arasındaki boşluk.
  final double gap;

  /// px / saniye.
  final double speed;

  @override
  State<LcdTicker> createState() => _LcdTickerState();
}

class _LcdTickerState extends State<LcdTicker>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _offset = ValueNotifier<double>(0);
  Duration _last = Duration.zero;
  double _period = 0; // metin genişliği + boşluk; 0 → akmıyor
  TextPainter? _tp; // akan metnin ölçülüp çizildiği painter

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_period <= 0) return;
    _offset.value = (_offset.value + dt * widget.speed) % _period;
  }

  void _setScrolling(bool scroll, double period) {
    _period = scroll ? period : 0;
    if (scroll && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!scroll && _ticker.isActive) {
      _ticker.stop();
      _offset.value = 0;
    }
  }

  @override
  void didUpdateWidget(LcdTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _offset.value = 0;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _offset.dispose();
    _tp?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final style = KonsolText.lcd.copyWith(color: k.lcdForeground);
    final dim = style.copyWith(color: k.lcdForeground.withValues(alpha: 0.55));
    final reduced = KonsolMotion.reduced(context);
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);

    return Semantics(
      liveRegion: true,
      label: [widget.leading, widget.text, widget.trailing]
          .whereType<String>()
          .join(' '),
      excludeSemantics: true,
      child: Container(
        height: widget.height,
        padding: const EdgeInsets.symmetric(horizontal: KonsolSpacing.m),
        decoration: BoxDecoration(
          color: k.lcdBackground,
          borderRadius: KonsolRadii.keyBr,
        ),
        child: Row(
          children: [
            if (widget.leading != null) ...[
              Text(widget.leading!, style: dim),
              const SizedBox(width: KonsolSpacing.s),
            ],
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _tp?.dispose();
                  final tp = _tp = TextPainter(
                    text: TextSpan(text: widget.text, style: style),
                    textDirection: dir,
                    textScaler: scaler,
                    maxLines: 1,
                  )..layout();
                  final textW = tp.width;
                  final fits = textW <= constraints.maxWidth;
                  final scroll = !fits && !reduced;

                  // Build sırasında ticker başlatmak/durdurmak yerine çizimden sonra.
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _setScrolling(scroll, textW + widget.gap);
                  });

                  if (!scroll) {
                    return Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        widget.text,
                        style: style,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    );
                  }
                  return ClipRect(
                    child: CustomPaint(
                      size: Size(constraints.maxWidth, widget.height),
                      painter: _TickerPainter(
                        painter: tp,
                        offset: _offset,
                        period: textW + widget.gap,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.trailing != null) ...[
              const SizedBox(width: KonsolSpacing.s),
              Text(widget.trailing!, style: style),
            ],
          ],
        ),
      ),
    );
  }
}

class _TickerPainter extends CustomPainter {
  _TickerPainter({
    required this.painter,
    required this.offset,
    required this.period,
  }) : super(repaint: offset);

  final TextPainter painter;
  final ValueNotifier<double> offset;
  final double period;

  @override
  void paint(Canvas canvas, Size size) {
    final y = (size.height - painter.height) / 2;
    var x = -offset.value;
    while (x < size.width) {
      painter.paint(canvas, Offset(x, y));
      x += period;
    }
  }

  @override
  bool shouldRepaint(_TickerPainter old) =>
      old.painter != painter || old.period != period;
}
