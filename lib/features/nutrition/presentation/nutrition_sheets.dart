import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/enums.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/nutrition_models.dart';
import '../data/nutrition_providers.dart';
import 'nutrition_format.dart';

Future<T?> _sheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.konsol.panel,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(KonsolRadii.panel)),
      ),
      builder: (_) => child,
    );

Widget _sheetBody(BuildContext context, String title, List<Widget> children) {
  final locale = Localizations.localeOf(context);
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
            konsolUpper('${KonsolChannel.nutrition.code} · $title', locale),
            style: KonsolText.label.copyWith(color: context.konsol.inkMuted),
          ),
          const SizedBox(height: KonsolSpacing.m),
          ...children,
        ],
      ),
    ),
  );
}

const _number = TextInputType.numberWithOptions(decimal: true);

// ---------------------------------------------------------------------------
// Kendi besinin
// ---------------------------------------------------------------------------

/// Kendi besinini ekleme formu. Kaydedilirse yeni besin (porsiyon seçimine
/// hazır) döner.
Future<FoodItem?> showCustomFoodSheet(BuildContext context, {String? name}) =>
    _sheet<FoodItem>(context, CustomFoodSheet(initialName: name));

class CustomFoodSheet extends ConsumerStatefulWidget {
  const CustomFoodSheet({super.key, this.initialName});

  final String? initialName;

  @override
  ConsumerState<CustomFoodSheet> createState() => _CustomFoodSheetState();
}

class _CustomFoodSheetState extends ConsumerState<CustomFoodSheet> {
  late final _name = TextEditingController(text: widget.initialName ?? '');
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _serving = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _kcal, _protein, _carbs, _fat, _serving]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final kcal = parseNumber(_kcal.text);
    final p = parseNumber(_protein.text) ?? 0;
    final c = parseNumber(_carbs.text) ?? 0;
    final f = parseNumber(_fat.text) ?? 0;
    final serving =
        _serving.text.trim().isEmpty ? null : parseNumber(_serving.text);
    void invalid() => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.nutritionInvalidFood)));
    if (kcal == null || (_serving.text.trim().isNotEmpty && serving == null)) {
      invalid();
      return;
    }
    setState(() => _saving = true);
    try {
      final id = await ref.read(nutritionRepositoryProvider).addCustomFood(
            name: _name.text,
            kcal: kcal,
            protein: p,
            carbs: c,
            fat: f,
            servingGrams: serving,
          );
      if (!mounted) return;
      Navigator.pop(
        context,
        FoodItem(
          id: id,
          name: _name.text.trim(),
          kind: FoodKind.basic,
          isCustom: true,
          per100g: Macros(kcal: kcal, protein: p, carbs: c, fat: f),
          portions: [
            if (serving != null)
              PortionItem(
                id: '$id:serving',
                unitKey: 'serving',
                label: l10n.nutritionServing,
                grams: serving,
                isDefault: true,
              ),
          ],
        ),
      );
    } on ArgumentError {
      if (!mounted) return;
      setState(() => _saving = false);
      invalid();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget field(TextEditingController c, String label, {String? suffix}) =>
        TextField(
          controller: c,
          keyboardType: _number,
          decoration: InputDecoration(labelText: label, suffixText: suffix),
        );

    return _sheetBody(context, l10n.nutritionCustomFood, [
      TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.nutritionFoodName),
      ),
      const SizedBox(height: KonsolSpacing.m),
      Text(
        konsolUpper(l10n.nutritionPer100g, Localizations.localeOf(context)),
        style: KonsolText.label.copyWith(color: context.konsol.inkMuted),
      ),
      const SizedBox(height: KonsolSpacing.xs),
      field(_kcal, l10n.nutritionCalories, suffix: 'kcal'),
      const SizedBox(height: KonsolSpacing.s),
      Row(
        children: [
          Expanded(child: field(_protein, l10n.nutritionProtein, suffix: 'g')),
          const SizedBox(width: KonsolSpacing.s),
          Expanded(child: field(_carbs, l10n.nutritionCarbs, suffix: 'g')),
          const SizedBox(width: KonsolSpacing.s),
          Expanded(child: field(_fat, l10n.nutritionFat, suffix: 'g')),
        ],
      ),
      const SizedBox(height: KonsolSpacing.m),
      field(_serving, l10n.nutritionServingGrams, suffix: 'g'),
      const SizedBox(height: KonsolSpacing.l),
      KonsolKey(
        label: l10n.save,
        style: KonsolKeyStyle.accent,
        expand: true,
        height: 48,
        onPressed: _saving ? null : _save,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Günlük hedefler
// ---------------------------------------------------------------------------

Future<void> showNutritionGoalsSheet(
        BuildContext context, NutritionGoals current) =>
    _sheet<void>(context, NutritionGoalsSheet(current: current));

class NutritionGoalsSheet extends ConsumerStatefulWidget {
  const NutritionGoalsSheet({super.key, required this.current});

  final NutritionGoals current;

  @override
  ConsumerState<NutritionGoalsSheet> createState() =>
      _NutritionGoalsSheetState();
}

class _NutritionGoalsSheetState extends ConsumerState<NutritionGoalsSheet> {
  late final TextEditingController _kcal;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    String t(double v) => v.round().toString();
    final g = widget.current;
    _kcal = TextEditingController(text: t(g.kcal));
    _protein = TextEditingController(text: t(g.protein));
    _carbs = TextEditingController(text: t(g.carbs));
    _fat = TextEditingController(text: t(g.fat));
  }

  @override
  void dispose() {
    for (final c in [_kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final kcal = parseNumber(_kcal.text);
    final p = parseNumber(_protein.text);
    final c = parseNumber(_carbs.text);
    final f = parseNumber(_fat.text);
    void invalid() => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.nutritionGoalsInvalid)));
    if (kcal == null || p == null || c == null || f == null) {
      invalid();
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(nutritionRepositoryProvider)
          .setGoals(kcal: kcal, protein: p, carbs: c, fat: f);
      if (mounted) Navigator.pop(context);
    } on ArgumentError {
      if (!mounted) return;
      setState(() => _saving = false);
      invalid();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final p = parseNumber(_protein.text) ?? 0;
    final c = parseNumber(_carbs.text) ?? 0;
    final f = parseNumber(_fat.text) ?? 0;
    final fromMacros = p * 4 + c * 4 + f * 9;

    Widget field(TextEditingController ctrl, String label, String suffix) =>
        TextField(
          controller: ctrl,
          keyboardType: _number,
          decoration: InputDecoration(labelText: label, suffixText: suffix),
          onChanged: (_) => setState(() {}),
        );

    return _sheetBody(context, l10n.nutritionGoalsTitle, [
      field(_kcal, l10n.nutritionCalories, 'kcal'),
      const SizedBox(height: KonsolSpacing.s),
      Row(
        children: [
          Expanded(child: field(_protein, l10n.nutritionProtein, 'g')),
          const SizedBox(width: KonsolSpacing.s),
          Expanded(child: field(_carbs, l10n.nutritionCarbs, 'g')),
          const SizedBox(width: KonsolSpacing.s),
          Expanded(child: field(_fat, l10n.nutritionFat, 'g')),
        ],
      ),
      const SizedBox(height: KonsolSpacing.s),
      Text(
        l10n.nutritionGoalsMacroSum(formatKcal(fromMacros, code)),
        style: KonsolText.label
            .copyWith(color: context.konsol.inkMuted, letterSpacing: 0),
      ),
      const SizedBox(height: KonsolSpacing.l),
      KonsolKey(
        label: l10n.save,
        style: KonsolKeyStyle.accent,
        expand: true,
        height: 48,
        onPressed: _saving ? null : _save,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Kayıt detayı: öğün değiştir / sil
// ---------------------------------------------------------------------------

Future<void> showEntrySheet(BuildContext context, MealEntryItem entry,
        String Function(MealEntryItem) portionText) =>
    _sheet<void>(context, _EntrySheet(entry: entry, portionText: portionText));

class _EntrySheet extends ConsumerWidget {
  const _EntrySheet({required this.entry, required this.portionText});

  final MealEntryItem entry;
  final String Function(MealEntryItem) portionText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final k = context.konsol;
    final repo = ref.read(nutritionRepositoryProvider);

    return _sheetBody(context, mealLabel(l10n, entry.meal), [
      Text(entry.foodName, style: Theme.of(context).textTheme.titleMedium),
      Text(
        '${portionText(entry)} · ${formatKcal(entry.macros.kcal, code)} kcal · '
        '${macroLine(l10n, entry.macros, code)}',
        style: KonsolText.label.copyWith(color: k.inkMuted, letterSpacing: 0),
      ),
      const SizedBox(height: KonsolSpacing.l),
      Text(
        konsolUpper(l10n.nutritionMoveTo, Localizations.localeOf(context)),
        style: KonsolText.label.copyWith(color: k.inkMuted),
      ),
      const SizedBox(height: KonsolSpacing.xs),
      Row(
        children: [
          for (var i = 0; i < mainMeals.length; i++) ...[
            if (i > 0) const SizedBox(width: KonsolSpacing.s),
            Expanded(
              child: KonsolKey(
                label: mealShort(l10n, mainMeals[i]),
                expand: true,
                selected: entry.meal == mainMeals[i],
                showLed: true,
                ledColor: k.nutrition,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                semanticLabel: mealLabel(l10n, mainMeals[i]),
                onPressed: () async {
                  await repo.moveEntry(entry.id, mainMeals[i]);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: KonsolSpacing.l),
      KonsolKey(
        label: l10n.deleteEntry,
        icon: Icons.delete_outline,
        expand: true,
        height: 48,
        onPressed: () async {
          await repo.deleteEntry(entry.id);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ]);
  }
}
