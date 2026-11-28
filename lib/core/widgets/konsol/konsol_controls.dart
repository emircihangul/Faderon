// Ayar kontrolleri — Konsol dilinde form parçaları.
//
//   KonsolSelectRow<ThemePreference>(
//     options: [(ThemePreference.system, 'Sistem'), ...],
//     selected: pref, onSelected: repo.setThemePreference)
//
//   KonsolStepper(label: 'Su', value: '2.500 ml',
//     onDecrease: () => ..., onIncrease: () => ...)
//
// Etiketler büyük harfe çevrilir ([konsolUpper]); değer olduğu gibi yazılır.

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';
import 'konsol_key.dart';

/// Tek seçimli tuş sırası: seçili tuşun LED'i yanar (SegmentedButton yerine).
class KonsolSelectRow<T> extends StatelessWidget {
  const KonsolSelectRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.ledColor,
    this.height = 44,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T>? onSelected;
  final Color? ledColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: KonsolSpacing.s),
          Expanded(
            child: KonsolKey(
              label: options[i].$2,
              selected: options[i].$1 == selected,
              showLed: true,
              ledColor: ledColor,
              expand: true,
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: KonsolSpacing.s),
              onPressed: onSelected == null
                  ? null
                  : () => onSelected!(options[i].$1),
            ),
          ),
        ],
      ],
    );
  }
}

/// Etiket + değer + −/+ tuşları. [trailing] verilirse −/+ yerine o gösterilir
/// (ör. hedef kilo yokken "AYARLA" tuşu).
class KonsolStepper extends StatelessWidget {
  const KonsolStepper({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.onDecrease,
    this.onIncrease,
    this.decreaseLabel,
    this.increaseLabel,
    this.muted = false,
    this.ledColor,
    this.trailing,
  });

  final String label;
  final String value;

  /// Değerin altındaki küçük not (ör. "VARSAYILAN").
  final String? detail;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  /// Ekran okuyucu için (ör. "Azalt").
  final String? decreaseLabel;
  final String? increaseLabel;

  /// Değer yer tutucu mu ("—"): soluk yazılır.
  final bool muted;

  /// Verilirse etiketin solunda yanık LED (kanal rengi).
  final Color? ledColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final labelStyle = KonsolText.label.copyWith(color: k.inkMuted);
    return Semantics(
      container: true,
      label: '$label: $value',
      child: Row(
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (ledColor != null) ...[
                        KonsolLed(on: true, color: ledColor),
                        const SizedBox(width: KonsolSpacing.s),
                      ],
                      Flexible(
                        child: Text(
                          konsolUpper(label, locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: labelStyle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KonsolText.valueMedium
                        .copyWith(color: muted ? k.inkMuted : k.ink),
                  ),
                  if (detail != null)
                    Text(
                      konsolUpper(detail!, locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle.copyWith(fontSize: 10),
                    ),
                ],
              ),
            ),
          ),
          if (trailing != null)
            trailing!
          else ...[
            KonsolKey(
              icon: Icons.remove,
              semanticLabel: decreaseLabel,
              onPressed: onDecrease,
            ),
            const SizedBox(width: KonsolSpacing.s),
            KonsolKey(
              icon: Icons.add,
              semanticLabel: increaseLabel,
              onPressed: onIncrease,
            ),
          ],
        ],
      ),
    );
  }
}

/// Panel içinde ince ayırıcı çizgi (1 px, konsol çizgi rengi).
class KonsolDivider extends StatelessWidget {
  const KonsolDivider({super.key, this.vertical = KonsolSpacing.m});

  final double vertical;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: vertical),
        child: Container(height: KonsolSizes.line, color: context.konsol.line),
      );
}
