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
  String get staleWorkoutTitle => 'Forgot to finish your workout?';

  @override
  String staleWorkoutBody(String start, String end) {
    return 'The workout you started on $start is still open. Finish it at your last set ($end)?';
  }

  @override
  String staleWorkoutEmptyBody(String start) {
    return 'The workout you started on $start is still open and has no sets. Delete it?';
  }

  @override
  String get staleWorkoutFinish => 'Finish at last set';

  @override
  String get staleWorkoutKeep => 'Still going';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count entries',
      one: 'Last entry',
    );
    return '$_temp0';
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

  @override
  String get water => 'Water';

  @override
  String waterGoal(String value) {
    return 'Goal $value ml';
  }

  @override
  String waterLeft(String value) {
    return '$value ml left';
  }

  @override
  String get waterReached => 'Water goal reached';

  @override
  String get waterGlass => 'Glass';

  @override
  String get waterCan => 'Can';

  @override
  String get waterBottle => 'Bottle';

  @override
  String addWaterAmount(String value) {
    return 'Add $value ml';
  }

  @override
  String get undoWater => 'Undo last water entry';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String streakShort(int count) {
    return 'Streak $count';
  }

  @override
  String get easyDay => 'Easy day';

  @override
  String easyDayOn(int percent) {
    return 'Easy day · goals $percent% · streak protected';
  }

  @override
  String easyDayLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count easy days left this month',
      one: '1 easy day left this month',
      zero: 'No easy days left this month',
    );
    return '$_temp0';
  }

  @override
  String get easyDayLimit => 'You\'ve used all your easy days this month';

  @override
  String get habits => 'Habits';

  @override
  String get habitsLast7 => 'Last 7 days · streak';

  @override
  String get habitsEmpty => 'No habits yet. Add your first one.';

  @override
  String get habitDo => 'Do';

  @override
  String get habitDone => 'Done';

  @override
  String get addHabit => 'Add habit';

  @override
  String get habitName => 'Name';

  @override
  String get habitNameHint => 'e.g. Vitamins, Reading';

  @override
  String get habitKindCheck => 'Yes / no';

  @override
  String get habitKindCount => 'Number';

  @override
  String get habitTarget => 'Daily target';

  @override
  String get habitUnit => 'Unit (optional)';

  @override
  String get habitUnitHint => 'e.g. pages';

  @override
  String get habitStep => 'Step';

  @override
  String get habitInvalid => 'Enter a name and a target above 0.';

  @override
  String get removeHabit => 'Remove habit';

  @override
  String removeHabitQuestion(String name) {
    return 'Remove \"$name\"? Its past entries are kept.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get sleep => 'Sleep';

  @override
  String get sleepLastNight => 'Last night';

  @override
  String get sleepNoEntry => 'No entry for last night yet';

  @override
  String get sleepLog => 'Sleep log';

  @override
  String get bedTime => 'Bed';

  @override
  String get wakeTime => 'Wake';

  @override
  String get sleepEarlier => '15 minutes earlier';

  @override
  String get sleepLater => '15 minutes later';

  @override
  String get sleepQuality => 'Quality · optional';

  @override
  String get sleepQuality1 => 'Poor';

  @override
  String get sleepQuality2 => 'Fair';

  @override
  String get sleepQuality3 => 'OK';

  @override
  String get sleepQuality4 => 'Good';

  @override
  String get sleepQuality5 => 'Great';

  @override
  String sleepGoal(String value) {
    return 'Goal $value';
  }

  @override
  String get sleepLast7 => 'Last 7 nights';

  @override
  String sleepAverage(String value) {
    return 'Avg $value';
  }

  @override
  String sleepWakeDay(String value) {
    return 'Woke up $value';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get saved => 'Saved';

  @override
  String get nutritionCalories => 'Calories';

  @override
  String get nutritionMacros => 'Macros';

  @override
  String get nutritionProtein => 'Protein';

  @override
  String get nutritionCarbs => 'Carbs';

  @override
  String get nutritionFat => 'Fat';

  @override
  String get nutritionProteinShort => 'P';

  @override
  String get nutritionCarbsShort => 'C';

  @override
  String get nutritionFatShort => 'F';

  @override
  String nutritionRemaining(String kcal) {
    return 'Left $kcal kcal';
  }

  @override
  String nutritionOver(String kcal) {
    return 'Over by $kcal kcal';
  }

  @override
  String nutritionGoalKcal(String kcal) {
    return 'Goal $kcal kcal';
  }

  @override
  String get nutritionGoals => 'Goals';

  @override
  String get nutritionGoalsTitle => 'Daily goals';

  @override
  String get nutritionGoalsDefault =>
      'These are default goals. Tap Goals to set your own.';

  @override
  String nutritionGoalsMacroSum(String kcal) {
    return 'Macros add up to $kcal kcal';
  }

  @override
  String get nutritionGoalsInvalid =>
      'Calories must be between 800 and 8000, macros 0–1000 g.';

  @override
  String get nutritionLast => 'Last';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get mealSahur => 'Suhoor';

  @override
  String get mealIftar => 'Iftar';

  @override
  String get mealBreakfastShort => 'Bkfst';

  @override
  String get mealLunchShort => 'Lunch';

  @override
  String get mealDinnerShort => 'Dinner';

  @override
  String get mealSnackShort => 'Snack';

  @override
  String get nutritionFrequent => 'Frequent';

  @override
  String get nutritionFrequentEmpty =>
      'Foods you add show up here. Tap a pad to log it again, long-press to change the amount.';

  @override
  String get nutritionAddFood => 'Add food';

  @override
  String get nutritionAdd => 'Add';

  @override
  String nutritionAdded(String name) {
    return 'Added: $name';
  }

  @override
  String get nutritionUndone => 'Undone';

  @override
  String get nutritionUndoLast => 'Undo last entry';

  @override
  String get nutritionNoEntries => 'Nothing logged today yet.';

  @override
  String get nutritionSearch => 'Search foods';

  @override
  String get nutritionFilterDishes => 'Dishes';

  @override
  String get nutritionFilterBasics => 'Basics';

  @override
  String get nutritionFilterFit => 'Fit';

  @override
  String get nutritionFilterMine => 'Mine';

  @override
  String get nutritionNoResults => 'No foods found';

  @override
  String get nutritionCreateCustom => 'Add your own food';

  @override
  String get nutritionCustomFood => 'Your own food';

  @override
  String get nutritionFoodName => 'Food name';

  @override
  String get nutritionPer100g => 'Values per 100 g';

  @override
  String get nutritionServingGrams => '1 serving (optional)';

  @override
  String get nutritionServing => 'serving';

  @override
  String get nutritionInvalidFood => 'Check the name and the values per 100 g.';

  @override
  String nutritionArchiveQuestion(String name) {
    return 'Remove \"$name\" from your foods? Past entries stay.';
  }

  @override
  String get nutritionByWeight => 'By weight';

  @override
  String get nutritionLess => 'Less';

  @override
  String get nutritionMore => 'More';

  @override
  String get nutritionApprox => 'approximate';

  @override
  String get nutritionMoveTo => 'Move to';

  @override
  String get todayMix => 'Today\'s mix';

  @override
  String get todayBalance => 'Balance';

  @override
  String get todayBalanceHint => 'Average of the 4 channels';

  @override
  String get todayWorkoutDone => 'Done';

  @override
  String get todayWorkoutActive => 'In progress';

  @override
  String get todayWorkoutNone => 'Not yet';

  @override
  String todayOpenChannel(String name) {
    return 'Open $name';
  }

  @override
  String get motivationTitle => 'Card of the day';

  @override
  String get motivationQuote => 'Thought';

  @override
  String get motivationChallenge => 'Mini challenge';

  @override
  String get motivationFact => 'Good to know';

  @override
  String get motivationData => 'From your data';

  @override
  String get motivationLookback => 'Looking back';

  @override
  String get motivationCelebration => 'Milestone';

  @override
  String get challengeComplete => 'Mark done';

  @override
  String get challengeCompleted => 'Completed';

  @override
  String get challengeEasy => 'Easy';

  @override
  String get challengeMedium => 'Medium';

  @override
  String get factNote => 'General information, not medical advice.';

  @override
  String get emptyNoSignal => 'No signal';

  @override
  String get exerciseSearchHint =>
      'Try another word, or add your own exercise with the button below.';

  @override
  String get nutritionFrequentEmptyTitle => 'No pads yet';

  @override
  String get nutritionNoResultsHint =>
      'Try a different spelling, or create your own food below.';

  @override
  String get settingsProfileGoals => 'Profile & goals';

  @override
  String settingsHello(String name) {
    return 'Hi, $name';
  }

  @override
  String get unitsMetricKey => 'KG · CM';

  @override
  String get unitsImperialKey => 'LB · IN';

  @override
  String get edit => 'Edit';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAboutBody =>
      'Workouts, nutrition, water, habits and body measurements on one console. Everything stays on your phone; no account, no internet needed.';

  @override
  String get settingsDataSource =>
      'Food values: USDA FoodData Central (SR Legacy, CC0 public domain). Dishes are calculated from recipes.';

  @override
  String get settingsFonts =>
      'Typefaces: Geist and Geist Mono (SIL Open Font License 1.1).';

  @override
  String get settingsDisclaimer => 'This app does not give medical advice.';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get profileSection => 'Profile';

  @override
  String get profileName => 'Your name';

  @override
  String get profileOptional => 'Optional';

  @override
  String get profileBirthYear => 'Birth year';

  @override
  String get profileHeight => 'Height';

  @override
  String get profileCurrentWeight => 'Current weight';

  @override
  String get profileCurrentWeightHint => 'Saved as your first weigh-in';

  @override
  String get profileInvalid =>
      'Some values look off. Check height, weight and birth year.';

  @override
  String get goalsDaily => 'Daily goals';

  @override
  String get goalTargetWeight => 'Target weight';

  @override
  String get goalTargetWeightHint => 'Leave empty for no target';

  @override
  String get goalsCalories => 'Calories & macros';

  @override
  String get goalsCaloriesNote =>
      'Calorie and macro goals live under GOALS on the Nutrition tab.';

  @override
  String get goalsOpenNutrition => 'Open Nutrition';

  @override
  String get goalsFromToday =>
      'New goals apply from today. Past days keep their old goals.';

  @override
  String get easyDayInfo => 'Streak protected';

  @override
  String get easyDayScaleLabel => 'On an easy day, goals drop to';

  @override
  String get easyDayPerMonthLabel => 'Easy days per month';

  @override
  String easyDaysPerMonthValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count per month',
      one: '1 per month',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String welcomeStep(int step, int total) {
    return 'Step $step/$total';
  }

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeBack => 'Back';

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeStart => 'Let\'s go';

  @override
  String get welcomeTitle => 'Mix your health.';

  @override
  String get welcomeBody =>
      'Five channels on one console: workouts, nutrition, water, habits and body. Push the faders up a little every day. Everything stays on your phone.';

  @override
  String get welcomeReady => 'Ready';

  @override
  String get welcomeProfileTitle => 'About you';

  @override
  String get welcomeProfileBody =>
      'All optional. You can change these later in Settings.';

  @override
  String get welcomeGoalsTitle => 'Your daily goals';

  @override
  String get welcomeGoalsBody =>
      'The channels on the Today tab fill up against these goals. Set calories later on the Nutrition tab.';

  @override
  String get channelHabitsShort => 'Habits';

  @override
  String fieldRange(String min, String max) {
    return 'Between $min and $max';
  }
}
