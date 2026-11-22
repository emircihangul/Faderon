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
}
