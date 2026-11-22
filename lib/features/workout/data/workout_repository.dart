import '../../../core/db/daos/workout_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/search.dart';
import 'workout_models.dart';

class WorkoutRepository {
  WorkoutRepository(this._dao);

  final WorkoutDao _dao;

  /// Seçili dildeki adlarla, alfabetik sıralı egzersiz listesi.
  Stream<List<ExerciseItem>> watchExercises(String locale) =>
      _dao.watchExercises(locale).map((rows) {
        final items = [
          for (final (e, local, fallback) in rows)
            ExerciseItem(
              id: e.id,
              name: e.customName ?? local?.name ?? fallback?.name ?? '?',
              searchAliases: e.isCustom
                  ? null
                  : (local?.searchAliases ?? fallback?.searchAliases),
              muscle: e.primaryMuscle,
              equipment: e.equipment,
              tracking: e.tracking,
              isCustom: e.isCustom,
            ),
        ];
        items.sort(
            (a, b) => foldForSearch(a.name).compareTo(foldForSearch(b.name)));
        return items;
      });

  Future<String> addCustomExercise({
    required String name,
    required MuscleGroup muscle,
    required Equipment equipment,
    required ExerciseTracking tracking,
  }) =>
      _dao.insertCustomExercise(
        name: name.trim(),
        muscle: muscle,
        equipment: equipment,
        tracking: tracking,
      );

  Future<void> archiveExercise(String id) => _dao.archiveExercise(id);
}
