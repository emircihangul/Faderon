// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Gym App';

  @override
  String get tabToday => 'Today';

  @override
  String get tabWorkout => 'Workout';

  @override
  String get tabNutrition => 'Nutrition';

  @override
  String get tabBody => 'Body';

  @override
  String get tabHabits => 'Habits';

  @override
  String get settings => 'Settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get units => 'Units';

  @override
  String get unitsMetric => 'Metric (kg, cm)';

  @override
  String get unitsImperial => 'Imperial (lb, in)';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get exerciseLibrary => 'Exercise library';

  @override
  String get exerciseLibrarySubtitle => 'Browse exercises or add your own';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get filterAll => 'All';

  @override
  String get noExercisesFound => 'No exercises found';

  @override
  String get newExercise => 'New exercise';

  @override
  String get customExercise => 'Custom exercise';

  @override
  String get exerciseName => 'Exercise name';

  @override
  String get muscleGroup => 'Muscle group';

  @override
  String get equipment => 'Equipment';

  @override
  String get trackingType => 'What to log';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get archive => 'Archive';

  @override
  String archiveExerciseQuestion(String name) {
    return 'Archive \"$name\"? It stays in your past workouts.';
  }

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleAbs => 'Abs';

  @override
  String get muscleQuads => 'Quads';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleAdductors => 'Adductors';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get equipmentBarbell => 'Barbell';

  @override
  String get equipmentDumbbell => 'Dumbbell';

  @override
  String get equipmentMachine => 'Machine';

  @override
  String get equipmentCable => 'Cable';

  @override
  String get equipmentKettlebell => 'Kettlebell';

  @override
  String get equipmentEzBar => 'EZ bar';

  @override
  String get equipmentSmithMachine => 'Smith machine';

  @override
  String get equipmentBand => 'Resistance band';

  @override
  String get equipmentNone => 'No equipment';

  @override
  String get equipmentOther => 'Other';

  @override
  String get trackingWeightReps => 'Weight × reps';

  @override
  String get trackingReps => 'Reps (bodyweight)';

  @override
  String get trackingDuration => 'Time';

  @override
  String get trackingDistanceDuration => 'Distance + time';
}
