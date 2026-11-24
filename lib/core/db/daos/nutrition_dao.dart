import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';
import '../tables/common.dart';

part 'nutrition_dao.g.dart';

/// Besin satırı + istenen dildeki ve İngilizce (yedek) çevirisi.
typedef FoodWithNames = (
  FoodRow food,
  FoodTranslationRow? local,
  FoodTranslationRow? fallback,
);

/// Besinler, porsiyonlar ve öğün kayıtları. Hedefler doğrudan veritabanı
/// üzerinden okunur.
@DriftAccessor(tables: [
  Foods,
  FoodTranslations,
  FoodPortions,
  PortionUnits,
  PortionUnitTranslations,
  MealEntries,
])
class NutritionDao extends DatabaseAccessor<AppDatabase>
    with _$NutritionDaoMixin {
  NutritionDao(super.db);

  static const fallbackLocale = 'en';

  AppDatabase get _db => attachedDatabase;

  /// [tables]'dan biri değişince [load]'u yeniden çalıştırıp sonucu
  /// yayınlayan akış (ilk değer hemen gelir).
  Stream<T> watchData<T>(
      List<TableInfo> tables, Future<T> Function() load) async* {
    yield await load();
    await for (final _ in tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await load();
    }
  }

  /// Besin listesi değişince (seed, kendi besinin, arşiv).
  List<TableInfo> get foodTables => [
        foods,
        foodTranslations,
        foodPortions,
        portionUnits,
        portionUnitTranslations,
      ];

  /// Günlük kayıt ekranı: kayıtlar, hedefler, besin adları.
  List<TableInfo> get dayTables => [
        mealEntries,
        _db.goals,
        foods,
        foodTranslations,
        portionUnitTranslations,
      ];

  // ---------- Besinler ----------

  /// Arşivlenmemiş tüm besinler. Çeviri o dilde yoksa İngilizcesi gelir.
  Future<List<FoodWithNames>> activeFoods(String locale) async {
    final local = alias(foodTranslations, 'loc');
    final fallback = alias(foodTranslations, 'fb');
    final query = select(foods).join([
      leftOuterJoin(
        local,
        local.foodId.equalsExp(foods.id) & local.locale.equals(locale),
      ),
      leftOuterJoin(
        fallback,
        fallback.foodId.equalsExp(foods.id) &
            fallback.locale.equals(fallbackLocale),
      ),
    ])
      ..where(foods.isArchived.equals(false) & foods.deletedAt.isNull());
    final rows = await query.get();
    return [
      for (final row in rows)
        (
          row.readTable(foods),
          row.readTableOrNull(local),
          row.readTableOrNull(fallback),
        ),
    ];
  }

  Future<List<FoodPortionRow>> allPortions() => (select(foodPortions)
        ..orderBy([
          (t) => OrderingTerm.asc(t.foodId),
          (t) => OrderingTerm.asc(t.orderIndex),
        ]))
      .get();

  /// Birim anahtarı → (birim, seçili dildeki adı; yoksa İngilizce).
  Future<Map<String, (PortionUnitRow, String)>> unitsWithNames(
      String locale) async {
    final units = await select(portionUnits).get();
    final names = await (select(portionUnitTranslations)
          ..where((t) => t.locale.isIn([locale, fallbackLocale])))
        .get();
    final byKey = <String, String>{};
    for (final n in names.where((n) => n.locale == fallbackLocale)) {
      byKey[n.unitKey] = n.name;
    }
    for (final n in names.where((n) => n.locale == locale)) {
      byKey[n.unitKey] = n.name;
    }
    return {for (final u in units) u.unitKey: (u, byKey[u.unitKey] ?? u.unitKey)};
  }

  /// id → seçili dildeki ad (arşivlenmiş besinler de; geçmiş kayıtlar için).
  Future<Map<String, String>> foodNames(Set<String> ids, String locale) async {
    if (ids.isEmpty) return {};
    final rows = await (select(foods)..where((t) => t.id.isIn(ids))).get();
    final tr = await (select(foodTranslations)
          ..where((t) =>
              t.foodId.isIn(ids) & t.locale.isIn([locale, fallbackLocale])))
        .get();
    final names = <String, String>{};
    for (final t in tr.where((t) => t.locale == fallbackLocale)) {
      names[t.foodId] = t.name;
    }
    for (final t in tr.where((t) => t.locale == locale)) {
      names[t.foodId] = t.name;
    }
    return {
      for (final f in rows) f.id: f.customName ?? names[f.id] ?? '?',
    };
  }

  Future<FoodRow?> foodById(String id) =>
      (select(foods)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Kullanıcının kendi besini (100 g değerleri) + isteğe bağlı porsiyonu.
  Future<String> insertCustomFood({
    required String name,
    required double kcal,
    required double protein,
    required double carbs,
    required double fat,
    double? servingGrams,
  }) async {
    final id = newId();
    await transaction(() async {
      await into(foods).insert(FoodsCompanion.insert(
        id: Value(id),
        customName: Value(name),
        kind: const Value(FoodKind.basic),
        kcalPer100g: kcal,
        proteinPer100g: protein,
        carbsPer100g: carbs,
        fatPer100g: fat,
        source: const Value(FoodSource.user),
      ));
      if (servingGrams != null) {
        await into(foodPortions).insert(FoodPortionsCompanion.insert(
          id: '$id:serving',
          foodId: id,
          unitKey: 'serving',
          grams: servingGrams,
          isDefault: const Value(true),
        ));
      }
    });
    return id;
  }

  Future<void> archiveFood(String id) =>
      (update(foods)..where((t) => t.id.equals(id))).write(FoodsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(nowMs()),
      ));

  // ---------- Öğün kayıtları ----------

  Future<List<MealEntryRow>> entriesBetween(String from, String to) =>
      (select(mealEntries)
            ..where((t) => t.deletedAt.isNull() & t.day.isBetweenValues(from, to))
            ..orderBy([
              (t) => OrderingTerm.asc(t.loggedAt),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();

  Future<String> insertEntry(MealEntriesCompanion entry) async {
    final id = newId();
    await into(mealEntries).insert(entry.copyWith(id: Value(id)));
    return id;
  }

  Future<MealEntryRow?> lastEntryOn(String day) => (select(mealEntries)
        ..where((t) => t.deletedAt.isNull() & t.day.equals(day))
        ..orderBy([
          (t) => OrderingTerm.desc(t.loggedAt),
          (t) => OrderingTerm.desc(t.createdAt),
        ])
        ..limit(1))
      .getSingleOrNull();

  Future<void> softDeleteEntry(String id) {
    final now = nowMs();
    return (update(mealEntries)..where((t) => t.id.equals(id))).write(
      MealEntriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  /// Kaydın öğününü değiştirir.
  Future<void> moveEntry(String id, MealType meal) =>
      (update(mealEntries)..where((t) => t.id.equals(id))).write(
        MealEntriesCompanion(mealType: Value(meal), updatedAt: Value(nowMs())),
      );

  // ---------- Hedefler ----------

  Future<List<(String, double)>> goalHistory(GoalType type) async {
    final rows = await (select(_db.goals)
          ..where((t) =>
              t.deletedAt.isNull() &
              t.type.equalsValue(type) &
              t.dayType.equalsValue(DayType.all))
          ..orderBy([
            (t) => OrderingTerm.asc(t.effectiveFrom),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
    return [for (final r in rows) (r.effectiveFrom, r.value)];
  }

  /// Hedefleri [day]'den itibaren geçerli yeni satırlar olarak yazar.
  Future<void> insertGoals(Map<GoalType, double> values, String day) =>
      batch((b) {
        final now = nowMs();
        for (final MapEntry(key: type, :value) in values.entries) {
          b.insert(
            _db.goals,
            GoalsCompanion.insert(
              type: type,
              value: value,
              effectiveFrom: day,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
        }
      });
}
