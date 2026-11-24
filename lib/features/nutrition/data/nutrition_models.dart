import '../../../core/db/enums.dart';
import '../../../core/utils/search.dart';
import '../../../core/utils/units.dart';

/// Kalori + makrolar (g). Toplanabilir, ölçeklenebilir.
class Macros {
  const Macros({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  static const zero = Macros(kcal: 0, protein: 0, carbs: 0, fat: 0);

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  Macros operator +(Macros o) => Macros(
        kcal: kcal + o.kcal,
        protein: protein + o.protein,
        carbs: carbs + o.carbs,
        fat: fat + o.fat,
      );

  Macros operator *(double f) => Macros(
        kcal: kcal * f,
        protein: protein * f,
        carbs: carbs * f,
        fat: fat * f,
      );

  @override
  String toString() =>
      'Macros(${kcal.toStringAsFixed(1)} kcal, P ${protein.toStringAsFixed(1)}, '
      'C ${carbs.toStringAsFixed(1)}, F ${fat.toStringAsFixed(1)})';
}

/// Besinin bir porsiyonu: "1 kase = 250 g". [label] seçili dilde birim adı.
class PortionItem {
  const PortionItem({
    required this.id,
    required this.unitKey,
    required this.label,
    required this.grams,
    required this.isDefault,
    this.regions = const [],
  });

  final String id;
  final String unitKey;
  final String label;
  final double grams;
  final bool isDefault;

  /// Birimin öne çıktığı bölgeler ("tr", "us"); boş → her yerde.
  final List<String> regions;
}

/// Arayüzde kullanılan besin: adı seçili dile göre çözülmüş, porsiyonları
/// kullanıcının bölgesine göre sıralanmış.
class FoodItem {
  FoodItem({
    required this.id,
    required this.name,
    this.searchAliases,
    required this.kind,
    this.group,
    this.cuisine,
    required this.isCustom,
    this.approx = false,
    required this.per100g,
    this.portions = const [],
  })  : searchText = foldForSearch('$name ${searchAliases ?? ''}'),
        _foldedName = foldForSearch(name);

  final String id;
  final String name;
  final String? searchAliases;
  final FoodKind kind;
  final String? group;
  final String? cuisine;
  final bool isCustom;
  final bool approx;

  /// 100 g'daki değerler.
  final Macros per100g;
  final List<PortionItem> portions;

  /// Ad + takma adlar, aramaya hazır.
  final String searchText;
  final String _foldedName;

  PortionItem? get defaultPortion {
    for (final p in portions) {
      if (p.isDefault) return p;
    }
    return portions.isEmpty ? null : portions.first;
  }

  /// [grams] gram bu besinin değerleri.
  Macros macrosFor(double grams) => per100g * (grams / 100);

  FoodItem withPortions(List<PortionItem> p) => FoodItem(
        id: id,
        name: name,
        searchAliases: searchAliases,
        kind: kind,
        group: group,
        cuisine: cuisine,
        isCustom: isCustom,
        approx: approx,
        per100g: per100g,
        portions: p,
      );
}

/// Günün tek kaydı.
class MealEntryItem {
  const MealEntryItem({
    required this.id,
    required this.meal,
    required this.foodId,
    required this.foodName,
    this.unitKey,
    this.portionLabel,
    this.portionCount,
    required this.grams,
    required this.macros,
    required this.loggedAt,
  });

  final String id;
  final MealType meal;
  final String foodId;
  final String foodName;
  final String? unitKey;

  /// Seçili dilde birim adı (porsiyonla girildiyse).
  final String? portionLabel;
  final double? portionCount;
  final double grams;
  final Macros macros;
  final int loggedAt;
}

/// Günlük kalori ve makro hedefleri.
class NutritionGoals {
  const NutritionGoals({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.isDefault = false,
  });

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  /// Kullanıcı hedef girmedi, varsayılanlar kullanılıyor.
  final bool isDefault;
}

/// Bir günün beslenme durumu.
class NutritionDay {
  const NutritionDay({
    required this.day,
    required this.entries,
    required this.goals,
  });

  final String day;

  /// Kayıt sırasına göre (eskiden yeniye).
  final List<MealEntryItem> entries;
  final NutritionGoals goals;

  Macros get totals =>
      entries.fold<Macros>(Macros.zero, (sum, e) => sum + e.macros);

  List<MealEntryItem> of(MealType meal) =>
      [for (final e in entries) if (e.meal == meal) e];

  Macros totalOf(MealType meal) =>
      of(meal).fold<Macros>(Macros.zero, (sum, e) => sum + e.macros);

  MealEntryItem? get last => entries.isEmpty ? null : entries.last;

  /// Kalan kalori (aşıldıysa negatif).
  double get remainingKcal => goals.kcal - totals.kcal;
}

/// Sık kullanılan besin + en çok seçilen porsiyonu (pad ızgarası).
class FrequentFood {
  const FrequentFood({
    required this.food,
    this.portion,
    this.count,
    required this.grams,
    required this.times,
  });

  final FoodItem food;

  /// null → gramla girildi.
  final PortionItem? portion;

  /// Porsiyon adedi (gramla girildiyse null).
  final double? count;
  final double grams;

  /// Son dönemde kaç kez eklendi.
  final int times;

  Macros get macros => food.macrosFor(grams);
}

// ---------------------------------------------------------------------------
// Saf yardımcılar (test edilir)
// ---------------------------------------------------------------------------

/// Arayüzde gösterilen öğünler ve sırası (sahur/iftar oruç modunda gelecek).
const mainMeals = [
  MealType.breakfast,
  MealType.lunch,
  MealType.dinner,
  MealType.snack,
];

/// Saate göre varsayılan öğün.
MealType mealForHour(int hour) {
  if (hour >= 4 && hour < 11) return MealType.breakfast;
  if (hour >= 11 && hour < 16) return MealType.lunch;
  if (hour >= 16 && hour < 22) return MealType.dinner;
  return MealType.snack;
}

/// Porsiyon birimlerinin hangi bölgeye göre öne alınacağı.
/// Türkçe → 'tr'; imperial birim seçiliyse → 'us'; değilse bölge yok.
String? portionRegion(String languageCode, UnitSystem units) {
  if (languageCode == 'tr') return 'tr';
  if (units == UnitSystem.imperial) return 'us';
  return null;
}

/// Porsiyonları sıralar: varsayılan → bölgedeki → her yerdeki → başka
/// bölgenin birimleri. Aynı grupta verilen sıra korunur.
List<PortionItem> sortPortions(List<PortionItem> portions, String? region) {
  int rank(PortionItem p) {
    if (p.isDefault) return 0;
    if (region != null && p.regions.contains(region)) return 1;
    if (p.regions.isEmpty) return 2;
    return 3;
  }

  final indexed = [for (var i = 0; i < portions.length; i++) (i, portions[i])];
  indexed.sort((a, b) {
    final r = rank(a.$2).compareTo(rank(b.$2));
    return r != 0 ? r : a.$1.compareTo(b.$1);
  });
  return [for (final (_, p) in indexed) p];
}

/// Arama ekranındaki filtre.
/// fit → sporcu besinleri (grup `sports` ya da takma adında "sporcu").
enum FoodFilter { all, dishes, basics, fit, mine }

/// Arama: her kelime ad ya da takma adlarda geçmeli. Sonuçlar alaka sırasına
/// göre: ad tam eşleşme → ad sorguyla başlıyor → adın bir kelimesi sorguyla
/// başlıyor → takma adda eşleşme → diğer; eşitlikte kısa ad önce.
List<FoodItem> searchFoods(
  List<FoodItem> all, {
  String query = '',
  FoodFilter filter = FoodFilter.all,
  int? limit,
}) {
  bool passes(FoodItem f) => switch (filter) {
        FoodFilter.all => true,
        FoodFilter.dishes => f.kind == FoodKind.dish && !f.isCustom,
        FoodFilter.basics => f.kind == FoodKind.basic && !f.isCustom,
        FoodFilter.fit => f.group == 'sports' || f.searchText.contains('sporcu'),
        FoodFilter.mine => f.isCustom,
      };

  final q = foldForSearch(query.trim()).replaceAll(RegExp(r'\s+'), ' ');
  final candidates = [
    for (final f in all)
      if (passes(f) && matchesAllWords(f.searchText, q)) f,
  ];

  if (q.isEmpty) {
    candidates.sort((a, b) => a._foldedName.compareTo(b._foldedName));
  } else {
    final first = q.split(' ').first;
    int score(FoodItem f) {
      final n = f._foldedName;
      if (n == q) return 0;
      if (n.startsWith(q)) return 1;
      final words = n.split(RegExp(r'[\s(),/%]+'));
      if (words.any((w) => w.startsWith(first))) return 2;
      if (matchesAllWords(n, q)) return 3;
      return 4; // sadece takma adlarda
    }

    final scored = [for (final f in candidates) (score(f), f)];
    scored.sort((a, b) {
      final s = a.$1.compareTo(b.$1);
      if (s != 0) return s;
      final l = a.$2.name.length.compareTo(b.$2.name.length);
      return l != 0 ? l : a.$2._foldedName.compareTo(b.$2._foldedName);
    });
    candidates
      ..clear()
      ..addAll(scored.map((e) => e.$2));
  }
  return limit == null || candidates.length <= limit
      ? candidates
      : candidates.sublist(0, limit);
}
