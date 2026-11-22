// KonsolKey — konsolun fiziksel tuşu.
//
//   KonsolKey(label: 'Seti kaydet', style: KonsolKeyStyle.accent, onPressed: ...)
//   KonsolKey(label: 'ÖĞLE', selected: meal == lunch, ledColor: k.nutrition, ...)
//
// - Basınca 3 px iner, gölge kaybolur, hafif titreşim.
// - `selected` → sol üstteki LED yanar (öğün seçici, tekrar tuşları gibi
//   "tek seçimli" tuş sıraları için).
// - Turuncu (accent) tuşun yazısı her temada koyu mürekkeptir.

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';
import 'konsol_pressable.dart';

enum KonsolKeyStyle {
  /// Gri tuş yüzeyi.
  normal,

  /// Turuncu ana tuş (ekranda en fazla bir tane).
  accent,
}

class KonsolKey extends StatelessWidget {
  const KonsolKey({
    super.key,
    this.label,
    this.child,
    this.icon,
    this.onPressed,
    this.onLongPress,
    this.style = KonsolKeyStyle.normal,
    this.selected = false,
    this.showLed = false,
    this.ledColor,
    this.expand = false,
    this.minWidth = KonsolSizes.tapTarget,
    this.height = KonsolSizes.keyMinHeight,
    this.padding = const EdgeInsets.symmetric(horizontal: KonsolSpacing.m),
    this.semanticLabel,
  }) : assert(label != null || child != null || icon != null);

  /// Tuş yazısı. Büyük harfe kendisi çevirir ([konsolUpper]).
  final String? label;

  /// [label] yerine özel içerik.
  final Widget? child;
  final IconData? icon;

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final KonsolKeyStyle style;

  /// Seçili tuşun LED'i yanar.
  final bool selected;

  /// Seçili değilken de sönük LED gösterilsin mi (tuş sırası hizalı dursun).
  final bool showLed;

  /// LED rengi; verilmezse ana vurgu.
  final Color? ledColor;

  /// Bulunduğu genişliği doldursun mu.
  final bool expand;
  final double minWidth;

  /// Tuş yüzünün yüksekliği (≥ 40). Derinlik (3 px) buna eklenir.
  final double height;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final accent = style == KonsolKeyStyle.accent;
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('en');

    final inkColor = accent ? KonsolPalette.lightInk : k.ink;
    final hasLed = selected || showLed;

    Widget content = child ??
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) Icon(icon, size: 18, color: inkColor),
            if (icon != null && label != null)
              const SizedBox(width: KonsolSpacing.s),
            if (label != null)
              Flexible(
                child: Text(
                  konsolUpper(label!, locale),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KonsolText.label.copyWith(
                    color: inkColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        );

    content = IconTheme.merge(
      data: IconThemeData(color: inkColor, size: 18),
      child: DefaultTextStyle.merge(
        style: KonsolText.label.copyWith(color: inkColor),
        child: content,
      ),
    );

    final key = KonsolPressable(
      onPressed: onPressed,
      onLongPress: onLongPress,
      borderRadius: KonsolRadii.keyBr,
      color: accent ? k.accent : k.keySurface,
      borderColor: accent ? k.accentEdge : k.line,
      shadowColor: accent ? k.accentEdge : k.keyShadow,
      builder: (context, pressed) => SizedBox(
        height: height,
        child: Stack(
          children: [
            Padding(
              padding: hasLed
                  ? padding.add(const EdgeInsets.only(left: 8))
                  : padding,
              // widthFactor: 1 → tuş yazısı kadar geniş (expand değilse).
              child: Center(widthFactor: expand ? null : 1, child: content),
            ),
            if (hasLed)
              Positioned(
                left: 8,
                top: (height - 6) / 2,
                child: KonsolLed(
                  on: selected,
                  color: ledColor ?? (accent ? KonsolPalette.lightInk : k.accent),
                ),
              ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: onPressed != null || onLongPress != null,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minWidth,
          minHeight: KonsolSizes.tapTarget,
        ),
        child: Align(
          widthFactor: expand ? null : 1,
          heightFactor: 1,
          child: expand ? SizedBox(width: double.infinity, child: key) : key,
        ),
      ),
    );
  }
}

/// Tek LED noktası (tuşlarda, kanal başlıklarında).
class KonsolLed extends StatelessWidget {
  const KonsolLed({
    super.key,
    required this.on,
    this.color,
    this.size = 6,
  });

  final bool on;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    return AnimatedContainer(
      duration: KonsolMotion.fillColor,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? (color ?? k.accent) : k.ledOff,
      ),
    );
  }
}
