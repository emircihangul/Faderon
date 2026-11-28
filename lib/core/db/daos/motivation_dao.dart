import 'package:drift/drift.dart';

import '../../services/motivation_stats.dart';
import '../app_database.dart';
import '../enums.dart';

part 'motivation_dao.g.dart';

/// Günün kartı, kutlamalar ve kartlar için gereken özet sorgular
/// (antrenman, beslenme, vücut tablolarından sadece okuma).
@DriftAccessor(tables: [DailyMotivation, Milestones])
class MotivationDao extends DatabaseAccessor<AppDatabase>
    with _$MotivationDaoMixin {
  MotivationDao(super.db);

  AppDatabase get _db => attachedDatabase;

  // ---------- Günün kartı ----------

  Future<DailyMotivationRow?> motivationOn(String day) =>
      (select(dailyMotivation)..where((t) => t.day.equals(day)))
          .getSingleOrNull();

  /// [from]–[to] arasında gösterilen içerik id'leri.
  Future<Set<String>> contentIdsBetween(String from, String to) async {
    final rows = await (select(dailyMotivation)
          ..where((t) => t.day.isBetweenValues(from, to)))
        .get();
    return {for (final r in rows) r.contentId};
  }

  /// Günün kartını yazar (o gün için kart varsa [replace] değilse dokunmaz)
  /// ve kutlama anahtarlarını kaydeder. Tek işlemde.
  Future<void> saveMotivation({
    required String day,
    required MotivationCardType type,
    required String contentId,
    String? params,
    List<String> milestoneKeys = const [],
    required int now,
    bool replace = false,
  }) =>
      transaction(() async {
        final existing = await motivationOn(day);
        if (existing != null && !replace) return;
        await into(dailyMotivation).insert(
          DailyMotivationCompanion.insert(
            day: day,
            cardType: type,
            contentId: contentId,
            params: Value(params),
            createdAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
        for (final key in milestoneKeys) {
          await into(milestones).insert(
            MilestonesCompanion.insert(milestoneKey: key, achievedAt: now),
            mode: InsertMode.insertOrIgnore,
          );
        }
      });

  Future<void> setChallengeCompleted(String day, int? at) =>
      (update(dailyMotivation)..where((t) => t.day.equals(day))).write(
          DailyMotivationCompanion(challengeCompletedAt: Value(at)));

  Future<Set<String>> achievedMilestones() async {
    final rows = await select(milestones).get();
    return {for (final r in rows) r.milestoneKey};
  }

  // ---------- Kartlar için veriler ----------

  /// Bitmiş antrenmanlar, eskiden yeniye.
  Future<List<WorkoutRow>> finishedWorkouts() => (select(_db.workouts)
        ..where((w) => w.endedAt.isNotNull() & w.deletedAt.isNull())
        ..orderBy([(w) => OrderingTerm.asc(w.startedAt)]))
      .get();

  /// Bitmiş antrenmanlardaki ağırlıklı, ısınma olmayan setler.
  Future<List<LiftSet>> liftSets() async {
    final s = _db.workoutSets;
    final we = _db.workoutExercises;
    final w = _db.workouts;
    final query = select(s).join([
      innerJoin(we, we.id.equalsExp(s.workoutExerciseId)),
      innerJoin(w, w.id.equalsExp(we.workoutId)),
    ])
      ..where(s.deletedAt.isNull() &
          s.completedAt.isNotNull() &
          s.isWarmup.equals(false) &
          s.weightKg.isBiggerThanValue(0) &
          we.deletedAt.isNull() &
          w.endedAt.isNotNull() &
          w.deletedAt.isNull());
    final rows = await query.get();
    return [
      for (final r in rows)
        (
          exerciseId: r.readTable(we).exerciseId,
          workoutId: r.readTable(w).id,
          day: r.readTable(w).day,
          startedAt: r.readTable(w).startedAt,
          weightKg: r.readTable(s).weightKg!,
          reps: r.readTable(s).reps ?? 0,
        ),
    ];
  }

  Future<List<MealEntryRow>> mealsBetween(String from, String to) =>
      (select(_db.mealEntries)
            ..where(
                (m) => m.deletedAt.isNull() & m.day.isBetweenValues(from, to)))
          .get();

  Future<String?> firstMealDay() async {
    final row = await (select(_db.mealEntries)
          ..where((m) => m.deletedAt.isNull())
          ..orderBy([(m) => OrderingTerm.asc(m.day)])
          ..limit(1))
        .getSingleOrNull();
    return row?.day;
  }

  Future<String?> firstBodyDay() async {
    final row = await (select(_db.bodyMeasurements)
          ..where((b) => b.deletedAt.isNull())
          ..orderBy([(b) => OrderingTerm.asc(b.day)])
          ..limit(1))
        .getSingleOrNull();
    return row?.day;
  }

  /// Kilo kayıtları, eskiden yeniye.
  Future<List<BodyMeasurementRow>> weights() => (select(_db.bodyMeasurements)
        ..where((b) =>
            b.deletedAt.isNull() & b.type.equalsValue(BodyMetric.weight))
        ..orderBy([(b) => OrderingTerm.asc(b.measuredAt)]))
      .get();

  /// Profilin oluşturulduğu an (uygulamanın ilk açılışı), UTC epoch ms.
  Future<int?> profileCreatedAt() async {
    final p = await (select(_db.userProfile)..limit(1)).getSingleOrNull();
    return p?.createdAt;
  }
}
