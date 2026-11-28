// KonsolEmptyState — veri yokken: sönük LED şeridi, ilki kanal renginde
// nabız atar ("sinyal bekleniyor"), altında etiket + açıklama + isteğe bağlı
// tuş.
//
//   KonsolEmptyState(
//     color: k.workout,
//     message: l10n.noWorkoutsYet,
//     actionLabel: l10n.startWorkout, onAction: ...)
//
// [compact] → panel içinde: LED şeridi küçük, sola yaslı.
// Azaltılmış harekette nabız kapanır, LED sabit yanar.

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'konsol_key.dart';

class KonsolEmptyState extends StatefulWidget {
  const KonsolEmptyState({
    super.key,
    required this.message,
    this.title,
    this.color,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.compact = false,
  });

  final String message;

  /// Üstteki etiket; verilmezse "SİNYAL YOK".
  final String? title;

  /// Nabız atan LED'in rengi (kanal rengi); verilmezse ana vurgu.
  final Color? color;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool compact;

  static const ledCount = 8;

  @override
  State<KonsolEmptyState> createState() => _KonsolEmptyStateState();
}

class _KonsolEmptyStateState extends State<KonsolEmptyState>
    with TickerProviderStateMixin {
  AnimationController? _pulse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final want = !KonsolMotion.reduced(context);
    if (want && _pulse == null) {
      _pulse = AnimationController(
        vsync: this,
        duration: KonsolMotion.pulseCycle ~/ 2,
      )..repeat(reverse: true);
    } else if (!want && _pulse != null) {
      _pulse!.dispose();
      _pulse = null;
    }
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);
    final color = widget.color ?? k.accent;
    final compact = widget.compact;
    final ledSize = compact ? 6.0 : 8.0;

    Widget led(int i) {
      if (i != 0) return _dot(k.ledOff, ledSize);
      final pulse = _pulse;
      if (pulse == null) return _dot(color, ledSize);
      return AnimatedBuilder(
        animation: pulse,
        builder: (context, _) => _dot(
          Color.lerp(k.ledOff, color,
              0.35 + 0.65 * Curves.easeInOut.transform(pulse.value))!,
          ledSize,
        ),
      );
    }

    final leds = ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < KonsolEmptyState.ledCount; i++) ...[
            if (i > 0) SizedBox(width: compact ? 4 : 6),
            led(i),
          ],
        ],
      ),
    );

    final align =
        compact ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final textAlign = compact ? TextAlign.start : TextAlign.center;

    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: compact ? KonsolSpacing.s : KonsolSpacing.xl),
      child: Column(
        crossAxisAlignment: align,
        mainAxisSize: MainAxisSize.min,
        children: [
          leds,
          SizedBox(height: compact ? KonsolSpacing.s : KonsolSpacing.m),
          Text(
            konsolUpper(widget.title ?? l10n.emptyNoSignal, locale),
            textAlign: textAlign,
            style: KonsolText.label.copyWith(color: k.inkMuted),
          ),
          const SizedBox(height: KonsolSpacing.xs),
          Text(
            widget.message,
            textAlign: textAlign,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: k.inkMuted),
          ),
          if (widget.actionLabel != null) ...[
            SizedBox(height: compact ? KonsolSpacing.s : KonsolSpacing.l),
            KonsolKey(
              label: widget.actionLabel,
              icon: widget.actionIcon,
              onPressed: widget.onAction,
            ),
          ],
        ],
      ),
    );
  }

  static Widget _dot(Color c, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      );
}
