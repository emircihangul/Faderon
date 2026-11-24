import 'package:drift/drift.dart' show Value;

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/nutrition_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/services/goal_progress.dart';
import '../../../core/utils/dates.dart';
import 'nutrition_models.dart';

/// Besin listesi, öğün kayıtları ve kalori/makro hedefleri.
class NutritionRepository {
  NutritionRepository(this._dao, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final NutritionDao _dao;
  final DateTime Function() _clock;

  /// Hedef girilmemişse kullanılan varsayılanlar (≈ 2000 kcal).
  static const defaultGoals = NutritionGoals(
    kcal: 2000,
    protein: 120,
    carbs: 225,
    fat: 65,
    isDefault: true,
  );

  /// Sık kullanılanlar için geriye bakılan gün sayısı.
  static const frequentWindowDays = 60;

  // ---------- Besin listesi ----------

  /// Arşivlenmemiş tüm besinler; adlar [locale]'de, porsiyonlar [region]'a
  /// göre sıralı (bkz. [portionRegion]).
  Stream<List<FoodItem>> watchFoods(String locale, String? region) =>
      _dao.watchData(_dao.foodTables, () => _foods(locale, region));

  Future<List<FoodItem>> _foods(String locale, String? region) async {
    final rows = await _dao.activeFoods(locale);
    final units = await _dao.unitsWithNames(locale);
    final portions = <String, List<PortionItem>>{};
    for (final p in await _dao.allPortions()) {
      final unit = units[p.unitKey];
      portions.putIfAbsent(p.foodId, () => []).add(PortionItem(
            id: p.id,
            unitKey: p.unitKey,
            label: p.customName ?? unit?.$2 ?? p.unitKey,
            grams: p.grams,
            isDefault: p.isDefault,
            regions: _regions(unit?.$1.regions),
          ));
    }
    return [
      for (final (f, local, fallback) in rows)
        FoodItem(
          id: f.id,
          name: f.customName ?? local?.name ?? fallback?.name ?? '?',
          searchAliases: local?.searchAliases ?? fallback?.searchAliases,
          kind: f.kind,
          group: f.foodGroup,
          cuisine: f.cuisine,
          isCustom: f.source == FoodSource.user,
          approx: f.approx,
          per100g: Macros(
            kcal: f.kcalPer100g,
            protein: f.proteinPer100g,
            carbs: f.carbsPer100g,
            fat: f.fatPer100g,
          ),
          portions: sortPortions(portions[f.id] ?? const [], region),
        ),
    ];
  }

  static List<String> _regions(String? csv) => csv == null || csv.isEmpty
      ? const []
      : csv.split(',').where((r) => r.isNotEmpty).toList();

  /// Kendi besinini ekler (değerler 100 g başına). [servingGrams] verilirse
  /// "1 porsiyon" varsayılan porsiyon olur.
  Future<String> addCustomFood({
    required String name,
    required double kcal,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
    double? servingGrams,
  }) {
    final n = name.trim();
    if (n.isEmpty) throw ArgumentError.value(name, 'name', 'boş olamaz');
    for (final (label, v) in [
      ('kcal', kcal),
      ('protein', protein),
      ('carbs', carbs),
      ('fat', fat),
    ]) {
      if (v < 0 || v.isNaN) throw ArgumentError.value(v, label, 'negatif olamaz');
    }
    if (kcal > 900 || protein + carbs + fat > 100) {
      throw ArgumentError('100 g için değerler çok yüksek');
    }
    if (servingGrams != null && (servingGrams <= 0 || servingGrams > 5000)) {
      throw ArgumentError.value(servingGrams, 'servingGrams');
    }
    return _dao.insertCustomFood(
      name: n,
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
      servingGrams: servingGrams,
    );
  }

  /// Sadece kullanıcının kendi besini arşivlenebilir.
  Future<void> archiveFood(String id) async {
    final f = await _dao.foodById(id);
    if (f == null || f.source != FoodSource.user) {
      throw ArgumentError.value(id, 'id', 'sadece kendi besinin arşivlenir');
    }
    await _dao.archiveFood(id);
  }

  // ---------- Öğün kayıtları ----------

  Stream<NutritionDay> watchDay(String day, String locale) =>
      _dao.watchData(_dao.dayTables, () => _day(day, locale));

  Future<NutritionDay> _day(String day, String locale) async {
    final rows = await _dao.entriesBetween(day, day);
    final names = await _dao.foodNames({for (final r in rows) r.foodId}, locale);
    final units = await _dao.unitsWithNames(locale);
    return NutritionDay(
      day: day,
      goals: await goalsOn(day),
      entries: [
        for (final r in rows)
          MealEntryItem(
            id: r.id,
            meal: r.mealType,
            foodId: r.foodId,
            foodName: names[r.foodId] ?? '?',
            unitKey: r.unitKey,
            portionLabel: r.unitKey == null ? null : units[r.unitKey]?.$2,
            portionCount: r.portionCount,
            grams: r.amountG,
            macros: Macros(
                kcal: r.kcal, protein: r.proteinG, carbs: r.carbsG, fat: r.fatG),
            loggedAt: r.loggedAt,
          ),
      ],
    );
  }

  /// Besin ekler. [portion] + [count] (ör. 1,5 kase) ya da sadece [grams].
  /// Gün, [at]'in (varsayılan: şimdi) yerel günüdür.
  Future<String> addEntry({
    required FoodItem food,
    required MealType meal,
    PortionItem? portion,
    double? count,
    double? grams,
    DateTime? at,
  }) {
    final double g;
    if (portion != null) {
      final c = count ?? 1;
      if (c <= 0 || c > 100) throw ArgumentError.value(c, 'count');
      g = portion.grams * c;
    } else {
      if (grams == null || grams <= 0 || grams > 5000) {
        throw ArgumentError.value(grams, 'grams');
      }
      g = grams;
    }
    final m = food.macrosFor(g);
    final when = at ?? _clock();
    return _dao.insertEntry(MealEntriesCompanion.insert(
      day: dayKey(when),
      mealType: meal,
      foodId: food.id,
      portionId: Value(portion?.id),
      unitKey: Value(portion?.unitKey),
      portionCount: Value(portion == null ? null : (count ?? 1)),
      amountG: g,
      loggedAt: when.toUtc().millisecondsSinceEpoch,
      kcal: m.kcal,
      proteinG: m.protein,
      carbsG: m.carbs,
      fatG: m.fat,
    ));
  }

  Future<void> deleteEntry(String id) => _dao.softDeleteEntry(id);

  Future<void> moveEntry(String id, MealType meal) => _dao.moveEntry(id, meal);

  /// O günün son kaydını geri alır. Kayıt yoksa false.
  Future<bool> undoLast(String day) async {
    final last = await _dao.lastEntryOn(day);
    if (last == null) return false;
    await _dao.softDeleteEntry(last.id);
    return true;
  }

  /// Son [frequentWindowDays] günde en çok eklenen besin + porsiyon
  /// ikilileri, çoktan aza (eşitlikte en son eklenen önce). [foods]:
  /// [watchFoods]'un son değeri (arşivlenmiş besinler atlanır).
  Future<List<FrequentFood>> frequentFoods(
    String today,
    List<FoodItem> foods, {
    int limit = 8,
  }) async {
    final rows =
        await _dao.entriesBetween(addDays(today, -frequentWindowDays), today);
    final byId = {for (final f in foods) f.id: f};
    final stats = <String, (int times, int lastAt, MealEntryRow row)>{};
    for (final r in rows) {
      // Porsiyonla girilenler porsiyon + adede, gramla girilenler grama göre.
      final key = r.unitKey == null
          ? '${r.foodId}|g|${r.amountG}'
          : '${r.foodId}|${r.unitKey}|${r.portionCount}';
      final s = stats[key];
      // Satırlar eskiden yeniye: son satır en yeni kayıt.
      stats[key] = ((s?.$1 ?? 0) + 1, r.loggedAt, r);
    }
    final sorted = stats.values.toList()
      ..sort((a, b) {
        final t = b.$1.compareTo(a.$1);
        return t != 0 ? t : b.$2.compareTo(a.$2);
      });

    final out = <FrequentFood>[];
    final seenFood = <String>{};
    for (final (times, _, r) in sorted) {
      final food = byId[r.foodId];
      if (food == null || !seenFood.add(r.foodId)) continue;
      PortionItem? portion;
      if (r.unitKey != null) {
        for (final p in food.portions) {
          if (p.unitKey == r.unitKey) portion = p;
        }
      }
      if (portion != null) {
        final c = r.portionCount ?? 1;
        out.add(FrequentFood(
            food: food,
            portion: portion,
            count: c,
            grams: portion.grams * c,
            times: times));
      } else {
        // Gramla girildi ya da porsiyon artık yok → gramla.
        out.add(FrequentFood(food: food, grams: r.amountG, times: times));
      }
      if (out.length >= limit) break;
    }
    return out;
  }

  // ---------- Hedefler ----------

  Future<NutritionGoals> goalsOn(String day) async {
    final kcal = goalValueOn(await _dao.goalHistory(GoalType.calories), day);
    final p = goalValueOn(await _dao.goalHistory(GoalType.proteinG), day);
    final c = goalValueOn(await _dao.goalHistory(GoalType.carbsG), day);
    final f = goalValueOn(await _dao.goalHistory(GoalType.fatG), day);
    const d = defaultGoals;
    return NutritionGoals(
      kcal: kcal ?? d.kcal,
      protein: p ?? d.protein,
      carbs: c ?? d.carbs,
      fat: f ?? d.fat,
      isDefault: kcal == null && p == null && c == null && f == null,
    );
  }

  /// Bugünden itibaren geçerli hedefleri kaydeder.
  Future<void> setGoals({
    required double kcal,
    required double protein,
    required double carbs,
    required double fat,
  }) {
    if (kcal < 800 || kcal > 8000) throw ArgumentError.value(kcal, 'kcal');
    for (final v in [protein, carbs, fat]) {
      if (v < 0 || v > 1000) throw ArgumentError.value(v, 'macro');
    }
    return _dao.insertGoals({
      GoalType.calories: kcal,
      GoalType.proteinG: protein,
      GoalType.carbsG: carbs,
      GoalType.fatG: fat,
    }, dayKey(_clock()));
  }
}
