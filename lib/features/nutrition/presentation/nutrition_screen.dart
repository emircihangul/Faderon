import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../data/nutrition_models.dart';
import '../data/nutrition_providers.dart';
import 'nutrition_format.dart';
import 'nutrition_sheets.dart';
import 'portion_sheet.dart';

/// Beslenme sekmesi (CH2): LCD'de kalan kcal, 24 LED'lik kalori çubuğu,
/// P/K/Y sürgüleri, öğün seçici, sık kullanılanlar pad ızgarası ve günün
/// kayıtları.
class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  /// Kalori çubuğu ve sürgüler hedefin %125'ine kadar gösterir; hedef
  /// çentiği bu yüzden 0,8'de.
  static const scaleMax = 1.25;
  static const kcalLeds = 24;

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  late MealType _meal = mealForHour(DateTime.now().hour);
  String? _flash;
  Timer? _flashTimer;

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _showFlash(String text) {
    _flashTimer?.cancel();
    setState(() => _flash = text);
    _flashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  Future<void> _addFrequent(FrequentFood f) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(nutritionRepositoryProvider).addEntry(
          food: f.food,
          meal: _meal,
          portion: f.portion,
          count: f.count,
          grams: f.portion == null ? f.grams : null,
        );
    if (mounted) _showFlash(l10n.nutritionAdded(f.food.name));
  }

  Future<void> _undo(String day) async {
    final l10n = AppLocalizations.of(context);
    if (await ref.read(nutritionRepositoryProvider).undoLast(day)) {
      HapticFeedback.lightImpact();
      if (mounted) _showFlash(l10n.nutritionUndone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final units = ref.watch(unitSystemProvider);
    final region = portionRegion(code, units);
    final today = todayKey();
    final day = ref.watch(nutritionDayProvider(today, code)).value;
    final frequent =
        ref.watch(frequentFoodsProvider(today, code, region)).value ??
            const <FrequentFood>[];

    if (day == null) {
      return TabPage(
        title: l10n.tabNutrition,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final totals = day.totals;
    final goals = day.goals;
    final remaining = day.remainingKcal;

    // LCD: mesaj > kalan > son kayıt > protein
    final parts = <String>[
      ?_flash,
      remaining >= 0
          ? l10n.nutritionRemaining(formatKcal(remaining, code))
          : l10n.nutritionOver(formatKcal(-remaining, code)),
      if (day.last != null)
        '${l10n.nutritionLast} ${day.last!.foodName} '
            '${formatKcal(day.last!.macros.kcal, code)} kcal',
      '${l10n.nutritionProteinShort} ${formatGrams(totals.protein.roundToDouble(), code)}'
          '/${formatGrams(goals.protein, code)} g',
    ];

    return TabPage(
      title: l10n.tabNutrition,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
            KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.xxl),
        children: [
          LcdTicker(
            leading: KonsolChannel.nutrition.code,
            text: konsolUpper(parts.join(' · '), locale),
            trailing: konsolUpper(
                DateFormat.MMMd(code).format(DateTime.now()), locale),
          ),
          const SizedBox(height: KonsolSpacing.m),
          _caloriePanel(day, l10n, code, locale),
          const SizedBox(height: KonsolSpacing.m),
          _macroPanel(day, l10n, code),
          const SizedBox(height: KonsolSpacing.m),
          _mealKeys(day, l10n, code),
          const SizedBox(height: KonsolSpacing.m),
          KonsolPanel(
            title: l10n.nutritionFrequent,
            trailing: mealLabel(l10n, _meal),
            child: _pads(frequent, l10n, units, code, locale),
          ),
          const SizedBox(height: KonsolSpacing.m),
          Row(
            children: [
              Expanded(
                child: KonsolKey(
                  label: l10n.nutritionAddFood,
                  icon: Icons.search,
                  style: KonsolKeyStyle.accent,
                  expand: true,
                  height: 48,
                  onPressed: () =>
                      context.push(Routes.addFoodFor(_meal)),
                ),
              ),
              const SizedBox(width: KonsolSpacing.s),
              KonsolKey(
                label: l10n.undo,
                height: 48,
                semanticLabel: l10n.nutritionUndoLast,
                onPressed: day.entries.isEmpty ? null : () => _undo(day.day),
              ),
            ],
          ),
          const SizedBox(height: KonsolSpacing.m),
          _log(day, l10n, units, code),
          if (goals.isDefault) ...[
            const SizedBox(height: KonsolSpacing.s),
            Text(
              l10n.nutritionGoalsDefault,
              style: KonsolText.label.copyWith(color: k.inkMuted, letterSpacing: 0),
            ),
          ],
        ],
      ),
    );
  }

  // ---------- Kalori ----------

  Widget _caloriePanel(
      NutritionDay day, AppLocalizations l10n, String code, Locale locale) {
    final k = context.konsol;
    final kcal = day.totals.kcal;
    final goal = day.goals.kcal;
    const max = NutritionScreen.scaleMax;
    final reached = kcal >= goal;
    return KonsolPanel(
      title: '${KonsolChannel.nutrition.code} · ${l10n.nutritionCalories}',
      trailing: l10n.nutritionGoalKcal(formatKcal(goal, code)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(formatKcal(kcal, code),
                  style: KonsolText.valueLarge.copyWith(color: k.ink)),
              const SizedBox(width: KonsolSpacing.s),
              Flexible(
                child: Text('/ ${formatKcal(goal, code)} KCAL',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KonsolText.label.copyWith(color: k.inkMuted)),
              ),
            ],
          ),
          const SizedBox(height: KonsolSpacing.s),
          LedLadder(
            value: goal <= 0 ? 0 : kcal / (goal * max),
            count: NutritionScreen.kcalLeds,
            axis: Axis.horizontal,
            thickness: 16,
            gap: 3,
            color: k.nutrition,
            hotFrom: 1 / max,
            hotColor: k.accent,
            pulseLast: !reached,
            semanticLabel: '${l10n.nutritionCalories} '
                '${formatKcal(kcal, code)} / ${formatKcal(goal, code)} kcal',
          ),
          const SizedBox(height: KonsolSpacing.xs),
          // Kalan / aşım: çubuğun altında, sağda.
          Text(
            konsolUpper(
                day.remainingKcal >= 0
                    ? l10n.nutritionRemaining(
                        formatKcal(day.remainingKcal, code))
                    : l10n.nutritionOver(
                        formatKcal(-day.remainingKcal, code)),
                locale),
            textAlign: TextAlign.end,
            style: KonsolText.label.copyWith(
                color: day.remainingKcal >= 0
                    ? k.inkMuted
                    : Theme.of(context).colorScheme.error),
          ),
        ],
      ),
    );
  }

  // ---------- Makrolar ----------

  Widget _macroPanel(NutritionDay day, AppLocalizations l10n, String code) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final t = day.totals;
    final g = day.goals;
    const max = NutritionScreen.scaleMax;

    Widget macro(String name, double value, double goal) {
      final text =
          '${formatGrams(value.roundToDouble(), code)}/${formatGrams(goal, code)} g';
      return Expanded(
        child: Column(
          children: [
            Fader(
              value: goal <= 0 ? 0 : value / (goal * max),
              target: 1 / max,
              color: value > goal * 1.1 ? k.accent : k.nutrition,
              height: 112,
              semanticLabel: name,
              semanticValue: text,
            ),
            const SizedBox(height: KonsolSpacing.xs),
            Text(konsolUpper(name, locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KonsolText.label.copyWith(color: k.inkMuted)),
            Text(text, style: KonsolText.valueSmall.copyWith(color: k.ink)),
          ],
        ),
      );
    }

    return KonsolPanel(
      title: l10n.nutritionMacros,
      trailingWidget: KonsolKey(
        label: l10n.nutritionGoals,
        height: KonsolSizes.keyMinHeight,
        minWidth: 0,
        padding: const EdgeInsets.symmetric(horizontal: KonsolSpacing.s),
        onPressed: () => showNutritionGoalsSheet(context, g),
      ),
      child: Row(
        children: [
          macro(l10n.nutritionProtein, t.protein, g.protein),
          macro(l10n.nutritionCarbs, t.carbs, g.carbs),
          macro(l10n.nutritionFat, t.fat, g.fat),
        ],
      ),
    );
  }

  // ---------- Öğün seçici ----------

  Widget _mealKeys(NutritionDay day, AppLocalizations l10n, String code) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    return Row(
      children: [
        for (var i = 0; i < mainMeals.length; i++) ...[
          if (i > 0) const SizedBox(width: KonsolSpacing.s),
          Expanded(
            child: KonsolKey(
              selected: _meal == mainMeals[i],
              showLed: true,
              ledColor: k.nutrition,
              expand: true,
              height: 52,
              padding: const EdgeInsets.fromLTRB(6, 6, 4, 6),
              semanticLabel: mealLabel(l10n, mainMeals[i]),
              onPressed: () => setState(() => _meal = mainMeals[i]),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(konsolUpper(mealShort(l10n, mainMeals[i]), locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KonsolText.label.copyWith(color: k.inkMuted)),
                    Text(
                      formatKcal(day.totalOf(mainMeals[i]).kcal, code),
                      maxLines: 1,
                      style: KonsolText.valueSmall.copyWith(color: k.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ---------- Pad ızgarası ----------

  Widget _pads(List<FrequentFood> frequent, AppLocalizations l10n,
      UnitSystem units, String code, Locale locale) {
    final k = context.konsol;
    if (frequent.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: KonsolSpacing.s),
        child: Text(l10n.nutritionFrequentEmpty,
            style: TextStyle(color: k.inkMuted)),
      );
    }
    const perRow = 2;
    return Column(
      children: [
        for (var r = 0; r * perRow < frequent.length; r++)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : KonsolSpacing.s),
            child: Row(
              children: [
                for (var c = 0; c < perRow; c++) ...[
                  if (c > 0) const SizedBox(width: KonsolSpacing.s),
                  Expanded(
                    child: r * perRow + c < frequent.length
                        ? _pad(frequent[r * perRow + c], units, code, locale)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _pad(FrequentFood f, UnitSystem units, String code, Locale locale) {
    final detail = konsolUpper(
      '${portionText(grams: f.grams, label: f.portion?.label, count: f.count, units: units, locale: code)}'
      ' · ${formatKcal(f.macros.kcal, code)} kcal',
      locale,
    );
    return Pad(
      label: f.food.name,
      detail: detail,
      color: context.konsol.nutrition,
      onPressed: () => _addFrequent(f),
      // Uzun bas → porsiyonu değiştirerek ekle.
      onLongPress: () => showPortionSheet(context, food: f.food, meal: _meal),
    );
  }

  // ---------- Günün kayıtları ----------

  Widget _log(NutritionDay day, AppLocalizations l10n, UnitSystem units,
      String code) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    String portion(MealEntryItem e) => entryPortionText(e, units, code);

    if (day.entries.isEmpty) {
      return KonsolPanel(
        title: l10n.tabToday,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: KonsolSpacing.s),
          child: Text(l10n.nutritionNoEntries,
              style: TextStyle(color: k.inkMuted)),
        ),
      );
    }

    return KonsolPanel(
      title: l10n.tabToday,
      trailing: '${formatKcal(day.totals.kcal, code)} kcal',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final meal in [
            ...mainMeals,
            ...MealType.values.where((m) => !mainMeals.contains(m)),
          ])
            if (day.of(meal).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: KonsolSpacing.s),
                child: Row(
                  children: [
                    Text(konsolUpper(mealLabel(l10n, meal), locale),
                        style: KonsolText.label.copyWith(color: k.nutrition)),
                    const Spacer(),
                    Text('${formatKcal(day.totalOf(meal).kcal, code)} KCAL',
                        style: KonsolText.label.copyWith(color: k.inkMuted)),
                  ],
                ),
              ),
              for (final e in day.of(meal))
                InkWell(
                  onTap: () => showEntrySheet(context, e, portion),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: KonsolSpacing.s),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: k.line)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.foodName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: k.ink)),
                              Text(
                                portion(e),
                                style: KonsolText.label.copyWith(
                                    color: k.inkMuted, letterSpacing: 0),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: KonsolSpacing.s),
                        Text(formatKcal(e.macros.kcal, code),
                            style:
                                KonsolText.valueSmall.copyWith(color: k.ink)),
                      ],
                    ),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}
