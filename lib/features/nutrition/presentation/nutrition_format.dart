import 'package:intl/intl.dart';

import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../l10n/app_localizations.dart';
import '../data/nutrition_models.dart';

/// "1.250" / "1,250"
String formatKcal(double kcal, String locale) =>
    NumberFormat('#,##0', locale).format(kcal.round());

/// Makro / gram: "12,5" (en fazla bir ondalık).
String formatGrams(double g, String locale) =>
    NumberFormat('#,##0.#', locale).format(g);

/// Porsiyon adedi: "1", "1,5", "0,25".
String formatCount(double c, String locale) =>
    NumberFormat('#,##0.##', locale).format(c);

/// "2,5" ya da "2.5" → 2.5; geçersizse null.
double? parseNumber(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

String mealLabel(AppLocalizations l10n, MealType m) => switch (m) {
      MealType.breakfast => l10n.mealBreakfast,
      MealType.lunch => l10n.mealLunch,
      MealType.dinner => l10n.mealDinner,
      MealType.snack => l10n.mealSnack,
      MealType.sahur => l10n.mealSahur,
      MealType.iftar => l10n.mealIftar,
    };

/// Tuşlarda kısa öğün adı.
String mealShort(AppLocalizations l10n, MealType m) => switch (m) {
      MealType.breakfast => l10n.mealBreakfastShort,
      MealType.lunch => l10n.mealLunchShort,
      MealType.dinner => l10n.mealDinnerShort,
      MealType.snack => l10n.mealSnackShort,
      MealType.sahur => l10n.mealSahur,
      MealType.iftar => l10n.mealIftar,
    };

/// Gram ya da ons (imperial).
String formatWeightAmount(double grams, UnitSystem units, String locale) =>
    units == UnitSystem.imperial
        ? '${formatGrams(gramsToOz(grams), locale)} oz'
        : '${formatGrams(grams, locale)} g';

/// "1,5 kase · 375 g" ya da "120 g".
String portionText({
  required double grams,
  String? label,
  double? count,
  required UnitSystem units,
  required String locale,
}) {
  final w = formatWeightAmount(grams, units, locale);
  if (label == null) return w;
  return '${formatCount(count ?? 1, locale)} $label · $w';
}

/// Kayıt satırının porsiyon metni.
String entryPortionText(MealEntryItem e, UnitSystem units, String locale) =>
    portionText(
      grams: e.grams,
      label: e.portionLabel,
      count: e.portionCount,
      units: units,
      locale: locale,
    );

/// "P 12 · K 30 · Y 5"
/// Harf ile değeri bölünmez boşlukla bağlar ("Y 12 g" satır sonunda ikiye
/// ayrılmasın); satır gerekirse sadece " · " ayıraçlarında kırılır.
String macroLine(AppLocalizations l10n, Macros m, String locale) {
  String part(String letter, double g) =>
      '$letter ${formatGrams(g, locale)}'.replaceAll(' ', '\u00A0');
  return '${part(l10n.nutritionProteinShort, m.protein)} · '
      '${part(l10n.nutritionCarbsShort, m.carbs)} · '
      '${part(l10n.nutritionFatShort, m.fat)}';
}

/// Arama listesindeki alt satır: varsayılan porsiyon ya da 100 g.
String foodSubtitle(AppLocalizations l10n, FoodItem f, UnitSystem units,
    String locale) {
  final p = f.defaultPortion;
  if (p == null) {
    return '100 g · ${formatKcal(f.per100g.kcal, locale)} kcal · '
        '${macroLine(l10n, f.per100g, locale)}';
  }
  final m = f.macrosFor(p.grams);
  return '${portionText(grams: p.grams, label: p.label, count: 1, units: units, locale: locale)}'
      ' · ${formatKcal(m.kcal, locale)} kcal';
}
