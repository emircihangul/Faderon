import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/features/workout/data/workout_models.dart';

ExerciseItem _ex(String name, MuscleGroup m, {String? aliases}) => ExerciseItem(
      id: name,
      name: name,
      searchAliases: aliases,
      muscle: m,
      equipment: Equipment.none,
      tracking: ExerciseTracking.reps,
      isCustom: false,
    );

void main() {
  final all = [
    _ex('Şınav', MuscleGroup.chest, aliases: 'push up'),
    _ex('Barfiks', MuscleGroup.back, aliases: 'pull up'),
    _ex('Plank', MuscleGroup.abs),
  ];

  test('filtre yoksa hepsi', () {
    expect(filterExercises(all).length, 3);
  });

  test('aksansız ve takma adla arama', () {
    expect(filterExercises(all, query: 'sinav').single.name, 'Şınav');
    expect(filterExercises(all, query: 'pull').single.name, 'Barfiks');
  });

  test('kas grubu filtresi', () {
    expect(filterExercises(all, muscle: MuscleGroup.abs).single.name, 'Plank');
    expect(filterExercises(all, query: 'plank', muscle: MuscleGroup.back),
        isEmpty);
  });
}
