import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/db/enums.dart';
import '../../../core/services/motivation_picker.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/presentation/habit_format.dart';
import '../data/motivation_models.dart';

/// Kart türünün etiketi ("Söz", "Mini meydan okuma" …).
String motivationTypeLabel(AppLocalizations l10n, MotivationCardType type) =>
    switch (type) {
      MotivationCardType.quote => l10n.motivationQuote,
      MotivationCardType.challenge => l10n.motivationChallenge,
      MotivationCardType.fact => l10n.motivationFact,
      MotivationCardType.data => l10n.motivationData,
      MotivationCardType.lookback => l10n.motivationLookback,
      MotivationCardType.celebration => l10n.motivationCelebration,
    };

/// Şablon değerlerini dile ve birime göre biçimler.
Map<String, String> motivationValues(MotivationCard card,
    AppLocalizations l10n, UnitSystem units, String locale) {
  return {
    for (final e in card.params.entries)
      e.key: switch (e.value) {
        CountParam(:final value) =>
          NumberFormat.decimalPattern(locale).format(value),
        TextParam(:final value) => value,
        WeightParam(:final kg) => formatWeight(kg, units, locale),
        MinutesParam(:final minutes) => formatDuration(l10n, minutes),
        ExerciseParam(:final exerciseId) =>
          card.exerciseNames[exerciseId] ?? '—',
      },
  };
}

/// Kartın ana metni (LCD şeridinde de kullanılır).
String motivationText(MotivationCard card, AppLocalizations l10n,
    UnitSystem units, String locale) {
  return switch (card.type) {
    MotivationCardType.quote => card.quote?.text ?? '',
    MotivationCardType.challenge => card.challenge?.title ?? '',
    MotivationCardType.fact => card.fact?.title ?? '',
    _ => card.template == null
        ? ''
        : fillTemplate(card.template!.text,
            motivationValues(card, l10n, units, locale)),
  };
}

/// Günün kartı paneli.
class MotivationCardView extends StatelessWidget {
  const MotivationCardView({
    super.key,
    required this.card,
    required this.units,
    this.onToggleChallenge,
  });

  final MotivationCard card;
  final UnitSystem units;
  final VoidCallback? onToggleChallenge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final big = TextStyle(fontSize: 17, height: 1.35, color: k.ink);
    final bold = big.copyWith(fontWeight: FontWeight.w600);
    final body = TextStyle(fontSize: 15, height: 1.4, color: k.inkMuted);
    final small = KonsolText.label.copyWith(color: k.inkMuted);
    final celebration = card.type == MotivationCardType.celebration;

    final Widget content = switch (card.type) {
      MotivationCardType.quote => Text(card.quote!.text, style: big),
      MotivationCardType.challenge => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(card.challenge!.title, style: bold)),
                const SizedBox(width: KonsolSpacing.s),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    konsolUpper(
                        card.challenge!.effort == 'medium'
                            ? l10n.challengeMedium
                            : l10n.challengeEasy,
                        locale),
                    style: small,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KonsolSpacing.xs),
            Text(card.challenge!.detail, style: body),
            const SizedBox(height: KonsolSpacing.m),
            KonsolKey(
              label: card.challengeDone
                  ? l10n.challengeCompleted
                  : l10n.challengeComplete,
              icon: card.challengeDone ? Icons.check : null,
              style: card.challengeDone
                  ? KonsolKeyStyle.normal
                  : KonsolKeyStyle.accent,
              selected: card.challengeDone,
              showLed: card.challengeDone,
              ledColor: k.accent,
              expand: true,
              onPressed: onToggleChallenge,
            ),
          ],
        ),
      MotivationCardType.fact => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(card.fact!.title, style: bold),
            const SizedBox(height: KonsolSpacing.xs),
            Text(card.fact!.text, style: big.copyWith(fontSize: 15)),
            const SizedBox(height: KonsolSpacing.s),
            Text(
              card.fact!.year == null
                  ? card.fact!.source
                  : '${card.fact!.source} · ${card.fact!.year}',
              style: body.copyWith(fontSize: 12),
            ),
            Text(l10n.factNote, style: body.copyWith(fontSize: 12)),
          ],
        ),
      _ => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (celebration) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: KonsolLed(on: true, color: k.accent, size: 8),
              ),
              const SizedBox(width: KonsolSpacing.s),
            ],
            Expanded(
              child: Text(
                motivationText(card, l10n, units, code),
                style: celebration ? bold : big,
              ),
            ),
          ],
        ),
    };

    return KonsolPanel(
      title: l10n.motivationTitle,
      trailing: motivationTypeLabel(l10n, card.type),
      child: content,
    );
  }
}
