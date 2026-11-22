import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/db/seed/exercise_seed.dart';
import 'package:gym_app/features/workout/data/workout_repository.dart';

const _id = '00000000-0000-5000-8000-000000000001';

ExerciseSeed _seed(int version, {String trName = 'Şınav'}) => ExerciseSeed(
      version: version,
      exercises: [
        SeedExercise(
          id: _id,
          muscle: MuscleGroup.chest,
          equipment: Equipment.none,
          tracking: ExerciseTracking.reps,
          names: {
            'en': (name: 'Push-Up', aliases: null),
            'tr': (name: trName, aliases: 'push up'),
          },
        ),
      ],
    );

void main() {
  late AppDatabase db;
  late WorkoutRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db.workoutDao);
  });
  tearDown(() => db.close());

  test('aynı sürüm ikinci kez yüklenmez, yeni sürüm günceller', () async {
    expect(await seedExercises(db, _seed(1)), isTrue);
    expect(await seedExercises(db, _seed(1)), isFalse);
    expect(await seedExercises(db, _seed(2, trName: 'Şınav (Klasik)')), isTrue);

    final tr = await repo.watchExercises('tr').first;
    expect(tr.single.name, 'Şınav (Klasik)');
  });

  test('çevirisi olmayan dilde İngilizce ad gelir', () async {
    await seedExercises(db, _seed(1));
    final de = await repo.watchExercises('de').first;
    expect(de.single.name, 'Push-Up');
  });

  test('kendi egzersizi eklenir, arşivlenince listeden çıkar', () async {
    final id = await repo.addCustomExercise(
      name: '  Landmine Press ',
      muscle: MuscleGroup.shoulders,
      equipment: Equipment.barbell,
      tracking: ExerciseTracking.weightReps,
    );
    var list = await repo.watchExercises('tr').first;
    expect(list.single.name, 'Landmine Press');
    expect(list.single.isCustom, isTrue);

    await repo.archiveExercise(id);
    list = await repo.watchExercises('tr').first;
    expect(list, isEmpty);
  });
}
