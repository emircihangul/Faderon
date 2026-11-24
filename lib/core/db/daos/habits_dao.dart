import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';
import '../tables/common.dart';

part 'habits_dao.g.dart';

/// Su, alışkanlık ve uyku sorguları. Hedefler, zor günler ve profil
/// (zor gün ölçeği) doğrudan veritabanı üzerinden okunur.
@DriftAccessor(tables: [WaterLogs, Habits, HabitLogs, SleepLogs])
class HabitsDao extends DatabaseAccessor<AppDatabase> with _$HabitsDaoMixin {
  HabitsDao(super.db);

  AppDatabase get _db => attachedDatabase;

  /// İlgili tablolardan biri değişince [load]'u yeniden çalıştırıp sonucu
  /// yayınlayan akış (ilk değer hemen gelir).
  Stream<T> watchData<T>(Future<T> Function() load) async* {
    yield await load();
    final updates = tableUpdates(TableUpdateQuery.onAllTables([
      waterLogs,
      habits,
      habitLogs,
      sleepLogs,
      _db.goals,
      _db.easyDays,
      _db.userProfile,
    ]));
    await for (final _ in updates) {
      yield await load();
    }
  }

  // ---------- Su ----------

  Future<List<WaterLogRow>> waterBetween(String from, String to) =>
      (select(waterLogs)
            ..where((t) => t.deletedAt.isNull() & t.day.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.asc(t.loggedAt)]))
          .get();

  /// İlk su kaydının günü (seri hesabının başlangıcı).
  Future<String?> firstWaterDay() async {
    final row = await (select(waterLogs)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.day)])
          ..limit(1))
        .getSingleOrNull();
    return row?.day;
  }

  Future<String> insertWater({
    required String day,
    required int loggedAt,
    required int amountMl,
  }) async {
    final id = newId();
    await into(waterLogs).insert(WaterLogsCompanion.insert(
      id: Value(id),
      day: day,
      loggedAt: loggedAt,
      amountMl: amountMl,
    ));
    return id;
  }

  Future<WaterLogRow?> lastWaterOn(String day) => (select(waterLogs)
        ..where((t) => t.deletedAt.isNull() & t.day.equals(day))
        ..orderBy([
          (t) => OrderingTerm.desc(t.loggedAt),
          (t) => OrderingTerm.desc(t.createdAt),
        ])
        ..limit(1))
      .getSingleOrNull();

  Future<void> softDeleteWater(String id) {
    final now = nowMs();
    return (update(waterLogs)..where((t) => t.id.equals(id))).write(
      WaterLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  // ---------- Alışkanlıklar ----------

  Future<List<HabitRow>> activeHabits() => (select(habits)
        ..where((t) => t.deletedAt.isNull() & t.isArchived.equals(false))
        ..orderBy([
          (t) => OrderingTerm.asc(t.orderIndex),
          (t) => OrderingTerm.asc(t.createdAt),
        ]))
      .get();

  Future<HabitRow?> habitById(String id) =>
      (select(habits)..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .getSingleOrNull();

  Future<int> _nextHabitOrder() async {
    final maxOrder = habits.orderIndex.max();
    final row =
        await (selectOnly(habits)..addColumns([maxOrder])).getSingle();
    return (row.read(maxOrder) ?? -1) + 1;
  }

  Future<String> insertHabit({
    required String name,
    required HabitKind kind,
    double? target,
    String? unit,
    double step = 1,
    required int createdAt,
  }) async {
    final id = newId();
    await into(habits).insert(HabitsCompanion.insert(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(createdAt),
      name: name,
      kind: kind,
      targetValue: Value(target),
      unit: Value(unit),
      step: Value(step),
      orderIndex: await _nextHabitOrder(),
    ));
    return id;
  }

  Future<void> archiveHabit(String id) =>
      (update(habits)..where((t) => t.id.equals(id))).write(HabitsCompanion(
        isArchived: const Value(true),
        updatedAt: Value(nowMs()),
      ));

  Future<List<HabitLogRow>> habitLogsBetween(String from, String to) =>
      (select(habitLogs)
            ..where(
                (t) => t.deletedAt.isNull() & t.day.isBetweenValues(from, to)))
          .get();

  Future<HabitLogRow?> habitLog(String habitId, String day) =>
      (select(habitLogs)
            ..where((t) =>
                t.habitId.equals(habitId) &
                t.day.equals(day) &
                t.deletedAt.isNull()))
          .getSingleOrNull();

  /// O günün değerini yazar (yoksa ekler, varsa günceller).
  Future<void> upsertHabitLog(String habitId, String day, double value) =>
      into(habitLogs).insert(
        HabitLogsCompanion.insert(habitId: habitId, day: day, value: value),
        onConflict: DoUpdate(
          (old) => HabitLogsCompanion(
            value: Value(value),
            updatedAt: Value(nowMs()),
            deletedAt: const Value(null),
          ),
          target: [habitLogs.habitId, habitLogs.day],
        ),
      );

  // ---------- Uyku ----------

  Future<List<SleepLogRow>> sleepBetween(String from, String to) =>
      (select(sleepLogs)
            ..where((t) => t.deletedAt.isNull() & t.day.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<String?> firstSleepDay() async {
    final row = await (select(sleepLogs)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.day)])
          ..limit(1))
        .getSingleOrNull();
    return row?.day;
  }

  Future<SleepLogRow?> sleepOn(String day) => (select(sleepLogs)
        ..where((t) => t.deletedAt.isNull() & t.day.equals(day))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
        ..limit(1))
      .getSingleOrNull();

  /// Gün başına bir kayıt: o gün için kayıt varsa günceller.
  Future<String> upsertSleep({
    required String day,
    required int bedTime,
    required int wakeTime,
    int? quality,
  }) async {
    final existing = await sleepOn(day);
    if (existing != null) {
      await (update(sleepLogs)..where((t) => t.id.equals(existing.id)))
          .write(SleepLogsCompanion(
        bedTime: Value(bedTime),
        wakeTime: Value(wakeTime),
        quality: Value(quality),
        updatedAt: Value(nowMs()),
      ));
      return existing.id;
    }
    final id = newId();
    await into(sleepLogs).insert(SleepLogsCompanion.insert(
      id: Value(id),
      day: day,
      bedTime: bedTime,
      wakeTime: wakeTime,
      quality: Value(quality),
    ));
    return id;
  }

  Future<void> softDeleteSleep(String id) {
    final now = nowMs();
    return (update(sleepLogs)..where((t) => t.id.equals(id))).write(
      SleepLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  // ---------- Hedefler, zor günler ----------

  /// Bir hedef türünün geçmişi (gün türü "all"), effective_from'a göre
  /// eskiden yeniye: [(gün, değer)].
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

  Future<Set<String>> easyDaysBetween(String from, String to) async {
    final rows = await (select(_db.easyDays)
          ..where((t) => t.day.isBetweenValues(from, to)))
        .get();
    return {for (final r in rows) r.day};
  }

  /// Zor günde hedeflerin çarpanı (profil; varsayılan 0,5).
  Future<double> easyDayScale() async {
    final profile =
        await (select(_db.userProfile)..limit(1)).getSingleOrNull();
    return profile?.easyDayScale ?? 0.5;
  }

  /// Ayda kullanılabilecek zor gün sayısı (profil; varsayılan 4).
  Future<int> easyDaysPerMonth() async {
    final profile =
        await (select(_db.userProfile)..limit(1)).getSingleOrNull();
    return profile?.easyDaysPerMonth ?? 4;
  }

  Future<void> insertEasyDay(String day, {required int createdAt}) =>
      into(_db.easyDays).insert(
        EasyDaysCompanion.insert(day: day, createdAt: createdAt),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> deleteEasyDay(String day) =>
      (delete(_db.easyDays)..where((t) => t.day.equals(day))).go();
}
