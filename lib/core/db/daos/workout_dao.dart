import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';
import '../tables/common.dart';

part 'workout_dao.g.dart';

/// Egzersiz satırı + istenen dildeki ve İngilizce (yedek) çevirisi.
typedef ExerciseWithNames = (
  ExerciseRow exercise,
  ExerciseTranslationRow? local,
  ExerciseTranslationRow? fallback,
);

@DriftAccessor(tables: [Exercises, ExerciseTranslations])
class WorkoutDao extends DatabaseAccessor<AppDatabase> with _$WorkoutDaoMixin {
  WorkoutDao(super.db);

  static const fallbackLocale = 'en';

  // ---------- Egzersiz kütüphanesi ----------

  /// Arşivlenmemiş tüm egzersizler. Çeviri o dilde yoksa İngilizcesi gelir.
  Stream<List<ExerciseWithNames>> watchExercises(String locale) {
    final local = alias(exerciseTranslations, 'loc');
    final fallback = alias(exerciseTranslations, 'fb');

    final query = select(exercises).join([
      leftOuterJoin(
        local,
        local.exerciseId.equalsExp(exercises.id) & local.locale.equals(locale),
      ),
      leftOuterJoin(
        fallback,
        fallback.exerciseId.equalsExp(exercises.id) &
            fallback.locale.equals(fallbackLocale),
      ),
    ])
      ..where(exercises.isArchived.equals(false) & exercises.deletedAt.isNull());

    return query.watch().map((rows) => [
          for (final row in rows)
            (
              row.readTable(exercises),
              row.readTableOrNull(local),
              row.readTableOrNull(fallback),
            ),
        ]);
  }

  Future<String> insertCustomExercise({
    required String name,
    required MuscleGroup muscle,
    required Equipment equipment,
    required ExerciseTracking tracking,
  }) async {
    final id = newId();
    await into(exercises).insert(ExercisesCompanion.insert(
      id: Value(id),
      customName: Value(name),
      primaryMuscle: muscle,
      equipment: equipment,
      tracking: Value(tracking),
      isCustom: const Value(true),
    ));
    return id;
  }

  Future<void> archiveExercise(String id) =>
      (update(exercises)..where((t) => t.id.equals(id))).write(
        ExercisesCompanion(
          isArchived: const Value(true),
          updatedAt: Value(nowMs()),
        ),
      );

  // ---------- Antrenman oturumu ----------
  // Antrenman tabloları accessor listesinde değil (yeniden üretim gerekmesin
  // diye); doğrudan veritabanı üzerinden erişilir.

  AppDatabase get _db => attachedDatabase;

  /// Antrenman ya da egzersiz tablolarından biri değişince [load]'u yeniden
  /// çalıştırıp sonucu yayınlayan akış (ilk değer hemen gelir).
  Stream<T> watchWorkoutData<T>(Future<T> Function() load) async* {
    yield await load();
    final updates = tableUpdates(TableUpdateQuery.onAllTables([
      _db.workouts,
      _db.workoutExercises,
      _db.workoutSets,
      exercises,
      exerciseTranslations,
    ]));
    await for (final _ in updates) {
      yield await load();
    }
  }

  /// Bitmemiş (devam eden) en son antrenman.
  Future<WorkoutRow?> activeWorkout() => (select(_db.workouts)
        ..where((w) => w.endedAt.isNull() & w.deletedAt.isNull())
        ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
        ..limit(1))
      .getSingleOrNull();

  Future<WorkoutRow?> workoutById(String id) => (select(_db.workouts)
        ..where((w) => w.id.equals(id) & w.deletedAt.isNull()))
      .getSingleOrNull();

  /// Bitmiş antrenmanlar, yeniden eskiye.
  Future<List<WorkoutRow>> finishedWorkouts({int limit = 100}) =>
      (select(_db.workouts)
            ..where((w) => w.endedAt.isNotNull() & w.deletedAt.isNull())
            ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
            ..limit(limit))
          .get();

  Future<List<WorkoutExerciseRow>> workoutExercisesOf(
      Iterable<String> workoutIds) async {
    final ids = workoutIds.toList();
    if (ids.isEmpty) return [];
    return (select(_db.workoutExercises)
          ..where((we) => we.workoutId.isIn(ids) & we.deletedAt.isNull())
          ..orderBy([(we) => OrderingTerm.asc(we.orderIndex)]))
        .get();
  }

  /// Tamamlanmış (silinmemiş) setler, sırayla.
  Future<List<WorkoutSetRow>> setsOf(Iterable<String> workoutExerciseIds) async {
    final ids = workoutExerciseIds.toList();
    if (ids.isEmpty) return [];
    return (select(_db.workoutSets)
          ..where((s) =>
              s.workoutExerciseId.isIn(ids) &
              s.deletedAt.isNull() &
              s.completedAt.isNotNull())
          ..orderBy([(s) => OrderingTerm.asc(s.setIndex)]))
        .get();
  }

  /// id → (egzersiz, seçili dildeki adı). Arşivlenmiş egzersizler de gelir
  /// (geçmiş antrenmanlarda görünsün diye).
  Future<Map<String, (ExerciseRow, String)>> exercisesByIds(
      Set<String> ids, String locale) async {
    if (ids.isEmpty) return {};
    final rows =
        await (select(exercises)..where((e) => e.id.isIn(ids))).get();
    final names = await (select(exerciseTranslations)
          ..where((t) =>
              t.exerciseId.isIn(ids) & t.locale.isIn({locale, fallbackLocale})))
        .get();
    String? nameIn(String id, String loc) {
      for (final t in names) {
        if (t.exerciseId == id && t.locale == loc) return t.name;
      }
      return null;
    }

    return {
      for (final e in rows)
        e.id: (
          e,
          e.customName ??
              nameIn(e.id, locale) ??
              nameIn(e.id, fallbackLocale) ??
              '?',
        ),
    };
  }

  /// Bu egzersizin, bitmiş antrenmanlardaki en son yapılışı (setleriyle).
  Future<(WorkoutRow, List<WorkoutSetRow>)?> lastPerformance(
      String exerciseId) async {
    final we = _db.workoutExercises;
    final w = _db.workouts;
    final query = select(we).join([
      innerJoin(w, w.id.equalsExp(we.workoutId)),
    ])
      ..where(we.exerciseId.equals(exerciseId) &
          we.deletedAt.isNull() &
          w.endedAt.isNotNull() &
          w.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(w.startedAt)])
      ..limit(5);
    for (final row in await query.get()) {
      final sets = await setsOf([row.readTable(we).id]);
      if (sets.isNotEmpty) return (row.readTable(w), sets);
    }
    return null;
  }

  /// Bitmiş antrenmanlarda bu egzersizde kaldırılan en yüksek ağırlık (kg).
  Future<double?> bestWeightKg(String exerciseId) async {
    final s = _db.workoutSets;
    final we = _db.workoutExercises;
    final w = _db.workouts;
    final maxW = s.weightKg.max();
    final query = selectOnly(s).join([
      innerJoin(we, we.id.equalsExp(s.workoutExerciseId), useColumns: false),
      innerJoin(w, w.id.equalsExp(we.workoutId), useColumns: false),
    ])
      ..addColumns([maxW])
      ..where(we.exerciseId.equals(exerciseId) &
          s.deletedAt.isNull() &
          s.completedAt.isNotNull() &
          we.deletedAt.isNull() &
          w.endedAt.isNotNull() &
          w.deletedAt.isNull());
    return (await query.getSingle()).read(maxW);
  }

  /// Yeni antrenman başlatır; zaten devam eden varsa onun id'sini döner.
  Future<String> startWorkout() async {
    final existing = await activeWorkout();
    if (existing != null) return existing.id;
    final id = newId();
    await into(_db.workouts).insert(WorkoutsCompanion.insert(
      id: Value(id),
      startedAt: nowMs(),
      day: todayKey(),
    ));
    return id;
  }

  Future<String> addExerciseToWorkout(String workoutId, String exerciseId) async {
    final existing = await workoutExercisesOf([workoutId]);
    final order = existing.isEmpty ? 0 : existing.last.orderIndex + 1;
    final id = newId();
    await into(_db.workoutExercises).insert(WorkoutExercisesCompanion.insert(
      id: Value(id),
      workoutId: workoutId,
      exerciseId: exerciseId,
      orderIndex: order,
    ));
    return id;
  }

  Future<String> insertCompletedSet(
    String workoutExerciseId, {
    int? reps,
    double? weightKg,
    int? durationSec,
    double? distanceM,
  }) async {
    final existing = await setsOf([workoutExerciseId]);
    final index = existing.isEmpty ? 0 : existing.last.setIndex + 1;
    final id = newId();
    await into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
      id: Value(id),
      workoutExerciseId: workoutExerciseId,
      setIndex: index,
      reps: Value(reps),
      weightKg: Value(weightKg),
      durationSec: Value(durationSec),
      distanceM: Value(distanceM),
      completedAt: Value(nowMs()),
    ));
    return id;
  }

  Future<void> softDeleteSet(String id) {
    final now = nowMs();
    return (update(_db.workoutSets)..where((s) => s.id.equals(id))).write(
      WorkoutSetsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  Future<void> softDeleteWorkoutExercise(String id) {
    final now = nowMs();
    return (update(_db.workoutExercises)..where((we) => we.id.equals(id)))
        .write(WorkoutExercisesCompanion(
      deletedAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  /// [endedAt] verilmezse şimdi (unutulan antrenmanı son setin saatiyle
  /// kapatmak için verilir).
  Future<void> finishWorkout(String id, {int? endedAt}) {
    final now = nowMs();
    return (update(_db.workouts)..where((w) => w.id.equals(id))).write(
      WorkoutsCompanion(endedAt: Value(endedAt ?? now), updatedAt: Value(now)),
    );
  }

  Future<void> softDeleteWorkout(String id) {
    final now = nowMs();
    return (update(_db.workouts)..where((w) => w.id.equals(id))).write(
      WorkoutsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
