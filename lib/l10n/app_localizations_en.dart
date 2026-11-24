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

  @override
  String get startWorkout => 'Start workout';

  @override
  String get continueWorkout => 'Continue workout';

  @override
  String get workoutInProgress => 'Workout in progress';

  @override
  String get finishWorkout => 'Finish';

  @override
  String get finishWorkoutQuestion => 'Finish this workout?';

  @override
  String get discardWorkoutQuestion =>
      'You haven\'t logged any sets. Discard this workout?';

  @override
  String get discard => 'Discard';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get logSet => 'Log set';

  @override
  String get undo => 'Undo';

  @override
  String get removeExercise => 'Remove exercise';

  @override
  String removeExerciseQuestion(String name) {
    return 'Remove \"$name\" from this workout? Its sets will be deleted too.';
  }

  @override
  String get emptyWorkout => 'Add an exercise to get started';

  @override
  String get lastTime => 'Last time';

  @override
  String get firstTime => 'First time';

  @override
  String get record => 'Record';

  @override
  String get newRecord => 'New record';

  @override
  String get reps => 'Reps';

  @override
  String get repsWord => 'reps';

  @override
  String get duration => 'Time';

  @override
  String get distance => 'Distance';

  @override
  String get rest => 'Rest';

  @override
  String get restSkip => 'Skip';

  @override
  String get restDone => 'Rest over';

  @override
  String get nextUp => 'Next';

  @override
  String get history => 'History';

  @override
  String get noWorkoutsYet => 'No workouts yet. Start your first one!';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String exercisesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get deleteWorkout => 'Delete workout';

  @override
  String get deleteWorkoutQuestion => 'Delete this workout?';

  @override
  String get volume => 'Volume';

  @override
  String get unitSec => 's';

  @override
  String get unitMin => 'min';

  @override
  String get bodyMetricWeight => 'Weight';

  @override
  String get bodyMetricWaist => 'Waist';

  @override
  String get bodyMetricChest => 'Chest';

  @override
  String get bodyMetricArm => 'Arm';

  @override
  String get bodyMetricHip => 'Hips';

  @override
  String get bodyMetricBodyFat => 'Body fat';

  @override
  String get bodyMetricNeck => 'Neck';

  @override
  String get bodyMetricThigh => 'Thigh';

  @override
  String get bodyMetricShoulder => 'Shoulders';

  @override
  String get bodySelectMetric => 'Measurement';

  @override
  String get bodyLastChange => 'Last · change';

  @override
  String bodyLastEntries(int count) {
    return 'Last $count entries';
  }

  @override
  String get bodyNoEntries => 'No entries yet. Set the dial and save.';

  @override
  String get bodyChange => 'Change';

  @override
  String get bodyLogged => 'Logged';

  @override
  String get bodyFirstEntry => 'First entry';

  @override
  String get bodyLast => 'Last';

  @override
  String get bodyGoal => 'Goal';

  @override
  String get bodyToGo => 'To go';

  @override
  String get bodySaved => 'Saved';

  @override
  String get bodyUndone => 'Removed';

  @override
  String decreaseBy(String value) {
    return 'Decrease by $value';
  }

  @override
  String increaseBy(String value) {
    return 'Increase by $value';
  }
}
