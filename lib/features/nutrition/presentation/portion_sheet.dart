import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../data/nutrition_models.dart';
import '../data/nutrition_providers.dart';
import 'nutrition_format.dart';

/// Besin için porsiyon + miktar + öğün seçip ekleme formu. Eklenirse `true`.
Future<bool?> showPortionSheet(
  BuildContext context, {
  required FoodItem food,
  required MealType meal,
}) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.konsol.panel,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(KonsolRadii.panel)),
      ),
      builder: (_) => PortionSheet(food: food, meal: meal),
    );

class PortionSheet extends ConsumerStatefulWidget {
  const PortionSheet({super.key, required this.food, required this.meal});

  final FoodItem food;
  final MealType meal;

  /// Porsiyon adedinin adımı ve sınırları.
  static const countStep = 0.5;
  static const minCount = 0.25;
  static const maxCount = 20.0;

  /// Gram / ons adımı.
  static const gramStep = 10.0;
  static const ozStep = 0.5;

  /// Tane tane sayılan birimler (yumurta, diş sarımsak...): adım 1, en az 1.
  static const wholeUnits = {'piece', 'piece_s', 'piece_m', 'piece_l', 'clove'};

  static bool isWhole(String unitKey) => wholeUnits.contains(unitKey);

  /// Adedi bir adım değiştirir: 0,25 ↔ 0,5 ↔ 1 ↔ 1,5 ...
  /// [whole] birimlerde 1 ↔ 2 ↔ 3 (araya düşmüş bir değer en yakın tama oturur).
  static double stepCount(double c, bool up, {bool whole = false}) {
    if (whole) {
      final base = up ? c.floorToDouble() : c.ceilToDouble();
      return (base + (up ? 1 : -1)).clamp(1.0, maxCount);
    }
    if (up) return c < countStep ? countStep : (c + countStep).clamp(minCount, maxCount);
    return c <= countStep ? minCount : (c - countStep).clamp(minCount, maxCount);
  }

  @override
  ConsumerState<PortionSheet> createState() => _PortionSheetState();
}

class _PortionSheetState extends ConsumerState<PortionSheet> {
  /// null → gram/ons ile giriş.
  PortionItem? _portion;
  double _count = 1;
  final _weight = TextEditingController();
  late MealType _meal = widget.meal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _portion = widget.food.defaultPortion;
    if (_portion == null) _weight.text = '100';
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  /// Seçili miktarın gramı (geçersizse null).
  double? _grams(UnitSystem units) {
    final p = _portion;
    if (p != null) return p.grams * _count;
    final v = parseNumber(_weight.text);
    if (v == null || v <= 0) return null;
    return units == UnitSystem.imperial ? ozToGrams(v) : v;
  }

  void _useWeight(UnitSystem units) {
    final g = _grams(units) ?? 100;
    final code = Localizations.localeOf(context).languageCode;
    setState(() {
      _portion = null;
      _weight.text = formatGrams(
          units == UnitSystem.imperial ? gramsToOz(g) : g.roundToDouble(), code);
    });
  }

  void _nudgeWeight(UnitSystem units, bool up) {
    final imperial = units == UnitSystem.imperial;
    final step = imperial ? PortionSheet.ozStep : PortionSheet.gramStep;
    final v = parseNumber(_weight.text) ?? 0;
    final next = ((v / step).round() + (up ? 1 : -1)) * step;
    if (next <= 0) return;
    final code = Localizations.localeOf(context).languageCode;
    setState(() => _weight.text = formatGrams(next, code));
  }

  Future<void> _add(UnitSystem units) async {
    final g = _grams(units);
    if (g == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(nutritionRepositoryProvider).addEntry(
            food: widget.food,
            meal: _meal,
            portion: _portion,
            count: _portion == null ? null : _count,
            grams: _portion == null ? g : null,
          );
      HapticFeedback.mediumImpact();
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final units = ref.watch(unitSystemProvider);
    final food = widget.food;
    final grams = _grams(units);
    final m = grams == null ? null : food.macrosFor(grams);
    final weightUnit = units == UnitSystem.imperial ? 'oz' : 'g';

    Widget unitKey(PortionItem? p) {
      final selected = p == null ? _portion == null : _portion?.id == p.id;
      final title = p == null ? weightUnit : p.label;
      return KonsolKey(
        selected: selected,
        showLed: true,
        ledColor: k.nutrition,
        height: 48,
        padding: const EdgeInsets.fromLTRB(KonsolSpacing.s, 4, KonsolSpacing.m, 4),
        semanticLabel: p == null
            ? l10n.nutritionByWeight
            : '${p.label} ${formatWeightAmount(p.grams, units, code)}',
        onPressed: () => p == null
            ? _useWeight(units)
            : setState(() {
                if (_portion?.id != p.id) _count = 1;
                _portion = p;
              }),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(konsolUpper(title, locale),
                style: KonsolText.label.copyWith(color: k.ink)),
            Text(
              p == null
                  ? konsolUpper(l10n.nutritionByWeight, locale)
                  : formatWeightAmount(p.grams, units, code),
              style: KonsolText.label.copyWith(color: k.inkMuted, letterSpacing: 0),
            ),
          ],
        ),
      );
    }

    Widget nudge(String label, String semantic, VoidCallback? onPressed) =>
        SizedBox(
          width: 56,
          child: KonsolKey(
            label: label,
            expand: true,
            height: 48,
            padding: EdgeInsets.zero,
            semanticLabel: semantic,
            onPressed: onPressed,
          ),
        );

    final p = _portion;
    final Widget amount;
    if (p != null) {
      amount = Row(
        children: [
          nudge('−', l10n.nutritionLess,
              _count > (PortionSheet.isWhole(p.unitKey) ? 1 : PortionSheet.minCount)
                  ? () => setState(() => _count = PortionSheet.stepCount(
                      _count, false,
                      whole: PortionSheet.isWhole(p.unitKey)))
                  : null),
          Expanded(
            child: Text(
              '${formatCount(_count, code)} × ${konsolUpper(p.label, locale)}',
              textAlign: TextAlign.center,
              style: KonsolText.valueMedium.copyWith(color: k.ink),
            ),
          ),
          nudge('+', l10n.nutritionMore,
              _count < PortionSheet.maxCount
                  ? () => setState(() => _count = PortionSheet.stepCount(
                      _count, true,
                      whole: PortionSheet.isWhole(p.unitKey)))
                  : null),
        ],
      );
    } else {
      amount = Row(
        children: [
          nudge('−', l10n.nutritionLess, () => _nudgeWeight(units, false)),
          const SizedBox(width: KonsolSpacing.s),
          Expanded(
            child: TextField(
              key: const ValueKey('portion-weight'),
              controller: _weight,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: KonsolText.valueMedium.copyWith(color: k.ink),
              decoration: InputDecoration(suffixText: weightUnit),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: KonsolSpacing.s),
          nudge('+', l10n.nutritionMore, () => _nudgeWeight(units, true)),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        KonsolSpacing.l,
        KonsolSpacing.l,
        KonsolSpacing.l,
        KonsolSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              konsolUpper(
                  '${KonsolChannel.nutrition.code} · ${l10n.nutritionAddFood}',
                  locale),
              style: KonsolText.label.copyWith(color: k.inkMuted),
            ),
            const SizedBox(height: KonsolSpacing.xs),
            Text(food.name, style: Theme.of(context).textTheme.titleMedium),
            Text(
              '100 g · ${formatKcal(food.per100g.kcal, code)} kcal · '
              '${macroLine(l10n, food.per100g, code)}'
              '${food.approx ? ' · ${l10n.nutritionApprox}' : ''}',
              style: KonsolText.label.copyWith(color: k.inkMuted, letterSpacing: 0),
            ),
            const SizedBox(height: KonsolSpacing.m),
            Wrap(
              spacing: KonsolSpacing.s,
              runSpacing: KonsolSpacing.s,
              children: [
                for (final portion in food.portions) unitKey(portion),
                unitKey(null),
              ],
            ),
            const SizedBox(height: KonsolSpacing.m),
            amount,
            const SizedBox(height: KonsolSpacing.m),
            // Özet: kcal + makrolar
            Container(
              padding: const EdgeInsets.all(KonsolSpacing.m),
              decoration: BoxDecoration(
                color: k.lcdBackground,
                borderRadius: KonsolRadii.keyBr,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    m == null ? '—' : formatKcal(m.kcal, code),
                    style: KonsolText.valueLarge.copyWith(color: k.lcdForeground),
                  ),
                  const SizedBox(width: KonsolSpacing.xs),
                  Text('KCAL',
                      style: KonsolText.label.copyWith(color: k.lcdForeground)),
                  const Spacer(),
                  if (m != null)
                    Flexible(
                      child: Text(
                        konsolUpper(
                            '${macroLine(l10n, m, code)} · ${formatWeightAmount(grams!, units, code)}',
                            locale),
                        textAlign: TextAlign.end,
                        style: KonsolText.label.copyWith(
                            color: k.lcdForeground.withValues(alpha: 0.75),
                            letterSpacing: 0),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: KonsolSpacing.m),
            Row(
              children: [
                for (var i = 0; i < mainMeals.length; i++) ...[
                  if (i > 0) const SizedBox(width: KonsolSpacing.s),
                  Expanded(
                    child: KonsolKey(
                      label: mealShort(l10n, mainMeals[i]),
                      expand: true,
                      selected: _meal == mainMeals[i],
                      showLed: true,
                      ledColor: k.nutrition,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      semanticLabel: mealLabel(l10n, mainMeals[i]),
                      onPressed: () => setState(() => _meal = mainMeals[i]),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: KonsolSpacing.l),
            KonsolKey(
              label: m == null
                  ? l10n.nutritionAdd
                  : '${l10n.nutritionAdd} · ${formatKcal(m.kcal, code)} kcal',
              style: KonsolKeyStyle.accent,
              expand: true,
              height: 48,
              onPressed: _saving || grams == null ? null : () => _add(units),
            ),
          ],
        ),
      ),
    );
  }
}
