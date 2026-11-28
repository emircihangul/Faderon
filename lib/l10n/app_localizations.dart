import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Temporary app name until the final name is chosen
  ///
  /// In en, this message translates to:
  /// **'Gym App'**
  String get appTitle;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get tabWorkout;

  /// No description provided for @tabNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get tabNutrition;

  /// No description provided for @tabBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get tabBody;

  /// No description provided for @tabHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get tabHabits;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (kg, cm)'**
  String get unitsMetric;

  /// No description provided for @unitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (lb, in)'**
  String get unitsImperial;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @exerciseLibrary.
  ///
  /// In en, this message translates to:
  /// **'Exercise library'**
  String get exerciseLibrary;

  /// No description provided for @exerciseLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse exercises or add your own'**
  String get exerciseLibrarySubtitle;

  /// No description provided for @searchExercises.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get searchExercises;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @noExercisesFound.
  ///
  /// In en, this message translates to:
  /// **'No exercises found'**
  String get noExercisesFound;

  /// No description provided for @newExercise.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get newExercise;

  /// No description provided for @customExercise.
  ///
  /// In en, this message translates to:
  /// **'Custom exercise'**
  String get customExercise;

  /// No description provided for @exerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise name'**
  String get exerciseName;

  /// No description provided for @muscleGroup.
  ///
  /// In en, this message translates to:
  /// **'Muscle group'**
  String get muscleGroup;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @trackingType.
  ///
  /// In en, this message translates to:
  /// **'What to log'**
  String get trackingType;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archiveExerciseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Archive \"{name}\"? It stays in your past workouts.'**
  String archiveExerciseQuestion(String name);

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscleShoulders;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @muscleForearms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscleForearms;

  /// No description provided for @muscleAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get muscleAbs;

  /// No description provided for @muscleQuads.
  ///
  /// In en, this message translates to:
  /// **'Quads'**
  String get muscleQuads;

  /// No description provided for @muscleHamstrings.
  ///
  /// In en, this message translates to:
  /// **'Hamstrings'**
  String get muscleHamstrings;

  /// No description provided for @muscleGlutes.
  ///
  /// In en, this message translates to:
  /// **'Glutes'**
  String get muscleGlutes;

  /// No description provided for @muscleAdductors.
  ///
  /// In en, this message translates to:
  /// **'Adductors'**
  String get muscleAdductors;

  /// No description provided for @muscleCalves.
  ///
  /// In en, this message translates to:
  /// **'Calves'**
  String get muscleCalves;

  /// No description provided for @muscleFullBody.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get muscleFullBody;

  /// No description provided for @muscleCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get muscleCardio;

  /// No description provided for @equipmentBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipmentBarbell;

  /// No description provided for @equipmentDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get equipmentDumbbell;

  /// No description provided for @equipmentMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get equipmentMachine;

  /// No description provided for @equipmentCable.
  ///
  /// In en, this message translates to:
  /// **'Cable'**
  String get equipmentCable;

  /// No description provided for @equipmentKettlebell.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell'**
  String get equipmentKettlebell;

  /// No description provided for @equipmentEzBar.
  ///
  /// In en, this message translates to:
  /// **'EZ bar'**
  String get equipmentEzBar;

  /// No description provided for @equipmentSmithMachine.
  ///
  /// In en, this message translates to:
  /// **'Smith machine'**
  String get equipmentSmithMachine;

  /// No description provided for @equipmentBand.
  ///
  /// In en, this message translates to:
  /// **'Resistance band'**
  String get equipmentBand;

  /// No description provided for @equipmentNone.
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get equipmentNone;

  /// No description provided for @equipmentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get equipmentOther;

  /// No description provided for @trackingWeightReps.
  ///
  /// In en, this message translates to:
  /// **'Weight × reps'**
  String get trackingWeightReps;

  /// No description provided for @trackingReps.
  ///
  /// In en, this message translates to:
  /// **'Reps (bodyweight)'**
  String get trackingReps;

  /// No description provided for @trackingDuration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get trackingDuration;

  /// No description provided for @trackingDistanceDuration.
  ///
  /// In en, this message translates to:
  /// **'Distance + time'**
  String get trackingDistanceDuration;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @continueWorkout.
  ///
  /// In en, this message translates to:
  /// **'Continue workout'**
  String get continueWorkout;

  /// No description provided for @workoutInProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout in progress'**
  String get workoutInProgress;

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishWorkout;

  /// No description provided for @finishWorkoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Finish this workout?'**
  String get finishWorkoutQuestion;

  /// No description provided for @discardWorkoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t logged any sets. Discard this workout?'**
  String get discardWorkoutQuestion;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @logSet.
  ///
  /// In en, this message translates to:
  /// **'Log set'**
  String get logSet;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @removeExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get removeExercise;

  /// No description provided for @removeExerciseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from this workout? Its sets will be deleted too.'**
  String removeExerciseQuestion(String name);

  /// No description provided for @emptyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Add an exercise to get started'**
  String get emptyWorkout;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time'**
  String get lastTime;

  /// No description provided for @firstTime.
  ///
  /// In en, this message translates to:
  /// **'First time'**
  String get firstTime;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get newRecord;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @repsWord.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get repsWord;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get duration;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @restSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get restSkip;

  /// No description provided for @restDone.
  ///
  /// In en, this message translates to:
  /// **'Rest over'**
  String get restDone;

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextUp;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noWorkoutsYet.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Start your first one!'**
  String get noWorkoutsYet;

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set} other{{count} sets}}'**
  String setsCount(int count);

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String exercisesCount(int count);

  /// No description provided for @deleteWorkout.
  ///
  /// In en, this message translates to:
  /// **'Delete workout'**
  String get deleteWorkout;

  /// No description provided for @deleteWorkoutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this workout?'**
  String get deleteWorkoutQuestion;

  /// No description provided for @staleWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot to finish your workout?'**
  String get staleWorkoutTitle;

  /// No description provided for @staleWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'The workout you started on {start} is still open. Finish it at your last set ({end})?'**
  String staleWorkoutBody(String start, String end);

  /// No description provided for @staleWorkoutEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The workout you started on {start} is still open and has no sets. Delete it?'**
  String staleWorkoutEmptyBody(String start);

  /// No description provided for @staleWorkoutFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish at last set'**
  String get staleWorkoutFinish;

  /// No description provided for @staleWorkoutKeep.
  ///
  /// In en, this message translates to:
  /// **'Still going'**
  String get staleWorkoutKeep;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @unitSec.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get unitSec;

  /// No description provided for @unitMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get unitMin;

  /// No description provided for @bodyMetricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get bodyMetricWeight;

  /// No description provided for @bodyMetricWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get bodyMetricWaist;

  /// No description provided for @bodyMetricChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get bodyMetricChest;

  /// No description provided for @bodyMetricArm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get bodyMetricArm;

  /// No description provided for @bodyMetricHip.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get bodyMetricHip;

  /// No description provided for @bodyMetricBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get bodyMetricBodyFat;

  /// No description provided for @bodyMetricNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get bodyMetricNeck;

  /// No description provided for @bodyMetricThigh.
  ///
  /// In en, this message translates to:
  /// **'Thigh'**
  String get bodyMetricThigh;

  /// No description provided for @bodyMetricShoulder.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get bodyMetricShoulder;

  /// No description provided for @bodySelectMetric.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get bodySelectMetric;

  /// No description provided for @bodyLastChange.
  ///
  /// In en, this message translates to:
  /// **'Last · change'**
  String get bodyLastChange;

  /// No description provided for @bodyLastEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last entry} other{Last {count} entries}}'**
  String bodyLastEntries(int count);

  /// No description provided for @bodyNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Set the dial and save.'**
  String get bodyNoEntries;

  /// No description provided for @bodyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get bodyChange;

  /// No description provided for @bodyLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get bodyLogged;

  /// No description provided for @bodyFirstEntry.
  ///
  /// In en, this message translates to:
  /// **'First entry'**
  String get bodyFirstEntry;

  /// No description provided for @bodyLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get bodyLast;

  /// No description provided for @bodyGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get bodyGoal;

  /// No description provided for @bodyToGo.
  ///
  /// In en, this message translates to:
  /// **'To go'**
  String get bodyToGo;

  /// No description provided for @bodySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get bodySaved;

  /// No description provided for @bodyUndone.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get bodyUndone;

  /// No description provided for @decreaseBy.
  ///
  /// In en, this message translates to:
  /// **'Decrease by {value}'**
  String decreaseBy(String value);

  /// No description provided for @increaseBy.
  ///
  /// In en, this message translates to:
  /// **'Increase by {value}'**
  String increaseBy(String value);

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @waterGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal {value} ml'**
  String waterGoal(String value);

  /// No description provided for @waterLeft.
  ///
  /// In en, this message translates to:
  /// **'{value} ml left'**
  String waterLeft(String value);

  /// No description provided for @waterReached.
  ///
  /// In en, this message translates to:
  /// **'Water goal reached'**
  String get waterReached;

  /// No description provided for @waterGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get waterGlass;

  /// No description provided for @waterCan.
  ///
  /// In en, this message translates to:
  /// **'Can'**
  String get waterCan;

  /// No description provided for @waterBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get waterBottle;

  /// No description provided for @addWaterAmount.
  ///
  /// In en, this message translates to:
  /// **'Add {value} ml'**
  String addWaterAmount(String value);

  /// No description provided for @undoWater.
  ///
  /// In en, this message translates to:
  /// **'Undo last water entry'**
  String get undoWater;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String streakDays(int count);

  /// No description provided for @streakShort.
  ///
  /// In en, this message translates to:
  /// **'Streak {count}'**
  String streakShort(int count);

  /// No description provided for @easyDay.
  ///
  /// In en, this message translates to:
  /// **'Easy day'**
  String get easyDay;

  /// No description provided for @easyDayOn.
  ///
  /// In en, this message translates to:
  /// **'Easy day · goals {percent}% · streak protected'**
  String easyDayOn(int percent);

  /// No description provided for @easyDayLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No easy days left this month} =1{1 easy day left this month} other{{count} easy days left this month}}'**
  String easyDayLeft(int count);

  /// No description provided for @easyDayLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used all your easy days this month'**
  String get easyDayLimit;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @habitsLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days · streak'**
  String get habitsLast7;

  /// No description provided for @habitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No habits yet. Add your first one.'**
  String get habitsEmpty;

  /// No description provided for @habitDo.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get habitDo;

  /// No description provided for @habitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get habitDone;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get habitName;

  /// No description provided for @habitNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Vitamins, Reading'**
  String get habitNameHint;

  /// No description provided for @habitKindCheck.
  ///
  /// In en, this message translates to:
  /// **'Yes / no'**
  String get habitKindCheck;

  /// No description provided for @habitKindCount.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get habitKindCount;

  /// No description provided for @habitTarget.
  ///
  /// In en, this message translates to:
  /// **'Daily target'**
  String get habitTarget;

  /// No description provided for @habitUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit (optional)'**
  String get habitUnit;

  /// No description provided for @habitUnitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. pages'**
  String get habitUnitHint;

  /// No description provided for @habitStep.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get habitStep;

  /// No description provided for @habitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a target above 0.'**
  String get habitInvalid;

  /// No description provided for @removeHabit.
  ///
  /// In en, this message translates to:
  /// **'Remove habit'**
  String get removeHabit;

  /// No description provided for @removeHabitQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"? Its past entries are kept.'**
  String removeHabitQuestion(String name);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @sleepLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get sleepLastNight;

  /// No description provided for @sleepNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No entry for last night yet'**
  String get sleepNoEntry;

  /// No description provided for @sleepLog.
  ///
  /// In en, this message translates to:
  /// **'Sleep log'**
  String get sleepLog;

  /// No description provided for @bedTime.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get bedTime;

  /// No description provided for @wakeTime.
  ///
  /// In en, this message translates to:
  /// **'Wake'**
  String get wakeTime;

  /// No description provided for @sleepEarlier.
  ///
  /// In en, this message translates to:
  /// **'15 minutes earlier'**
  String get sleepEarlier;

  /// No description provided for @sleepLater.
  ///
  /// In en, this message translates to:
  /// **'15 minutes later'**
  String get sleepLater;

  /// No description provided for @sleepQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality · optional'**
  String get sleepQuality;

  /// No description provided for @sleepQuality1.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get sleepQuality1;

  /// No description provided for @sleepQuality2.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get sleepQuality2;

  /// No description provided for @sleepQuality3.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get sleepQuality3;

  /// No description provided for @sleepQuality4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get sleepQuality4;

  /// No description provided for @sleepQuality5.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get sleepQuality5;

  /// No description provided for @sleepGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal {value}'**
  String sleepGoal(String value);

  /// No description provided for @sleepLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 nights'**
  String get sleepLast7;

  /// No description provided for @sleepAverage.
  ///
  /// In en, this message translates to:
  /// **'Avg {value}'**
  String sleepAverage(String value);

  /// No description provided for @sleepWakeDay.
  ///
  /// In en, this message translates to:
  /// **'Woke up {value}'**
  String sleepWakeDay(String value);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String hoursMinutes(int h, int m);

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @nutritionCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get nutritionCalories;

  /// No description provided for @nutritionMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get nutritionMacros;

  /// No description provided for @nutritionProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get nutritionProtein;

  /// No description provided for @nutritionCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get nutritionCarbs;

  /// No description provided for @nutritionFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get nutritionFat;

  /// No description provided for @nutritionProteinShort.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get nutritionProteinShort;

  /// No description provided for @nutritionCarbsShort.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get nutritionCarbsShort;

  /// No description provided for @nutritionFatShort.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get nutritionFatShort;

  /// No description provided for @nutritionRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left {kcal} kcal'**
  String nutritionRemaining(String kcal);

  /// No description provided for @nutritionOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {kcal} kcal'**
  String nutritionOver(String kcal);

  /// No description provided for @nutritionGoalKcal.
  ///
  /// In en, this message translates to:
  /// **'Goal {kcal} kcal'**
  String nutritionGoalKcal(String kcal);

  /// No description provided for @nutritionGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get nutritionGoals;

  /// No description provided for @nutritionGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily goals'**
  String get nutritionGoalsTitle;

  /// No description provided for @nutritionGoalsDefault.
  ///
  /// In en, this message translates to:
  /// **'These are default goals. Tap Goals to set your own.'**
  String get nutritionGoalsDefault;

  /// No description provided for @nutritionGoalsMacroSum.
  ///
  /// In en, this message translates to:
  /// **'Macros add up to {kcal} kcal'**
  String nutritionGoalsMacroSum(String kcal);

  /// No description provided for @nutritionGoalsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Calories must be between 800 and 8000, macros 0–1000 g.'**
  String get nutritionGoalsInvalid;

  /// No description provided for @nutritionLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get nutritionLast;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnack;

  /// No description provided for @mealSahur.
  ///
  /// In en, this message translates to:
  /// **'Suhoor'**
  String get mealSahur;

  /// No description provided for @mealIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get mealIftar;

  /// No description provided for @mealBreakfastShort.
  ///
  /// In en, this message translates to:
  /// **'Bkfst'**
  String get mealBreakfastShort;

  /// No description provided for @mealLunchShort.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunchShort;

  /// No description provided for @mealDinnerShort.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinnerShort;

  /// No description provided for @mealSnackShort.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnackShort;

  /// No description provided for @nutritionFrequent.
  ///
  /// In en, this message translates to:
  /// **'Frequent'**
  String get nutritionFrequent;

  /// No description provided for @nutritionFrequentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Foods you add show up here. Tap a pad to log it again, long-press to change the amount.'**
  String get nutritionFrequentEmpty;

  /// No description provided for @nutritionAddFood.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get nutritionAddFood;

  /// No description provided for @nutritionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get nutritionAdd;

  /// No description provided for @nutritionAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String nutritionAdded(String name);

  /// No description provided for @nutritionUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get nutritionUndone;

  /// No description provided for @nutritionUndoLast.
  ///
  /// In en, this message translates to:
  /// **'Undo last entry'**
  String get nutritionUndoLast;

  /// No description provided for @nutritionNoEntries.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today yet.'**
  String get nutritionNoEntries;

  /// No description provided for @nutritionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get nutritionSearch;

  /// No description provided for @nutritionFilterDishes.
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get nutritionFilterDishes;

  /// No description provided for @nutritionFilterBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get nutritionFilterBasics;

  /// No description provided for @nutritionFilterFit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get nutritionFilterFit;

  /// No description provided for @nutritionFilterMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get nutritionFilterMine;

  /// No description provided for @nutritionNoResults.
  ///
  /// In en, this message translates to:
  /// **'No foods found'**
  String get nutritionNoResults;

  /// No description provided for @nutritionCreateCustom.
  ///
  /// In en, this message translates to:
  /// **'Add your own food'**
  String get nutritionCreateCustom;

  /// No description provided for @nutritionCustomFood.
  ///
  /// In en, this message translates to:
  /// **'Your own food'**
  String get nutritionCustomFood;

  /// No description provided for @nutritionFoodName.
  ///
  /// In en, this message translates to:
  /// **'Food name'**
  String get nutritionFoodName;

  /// No description provided for @nutritionPer100g.
  ///
  /// In en, this message translates to:
  /// **'Values per 100 g'**
  String get nutritionPer100g;

  /// No description provided for @nutritionServingGrams.
  ///
  /// In en, this message translates to:
  /// **'1 serving (optional)'**
  String get nutritionServingGrams;

  /// No description provided for @nutritionServing.
  ///
  /// In en, this message translates to:
  /// **'serving'**
  String get nutritionServing;

  /// No description provided for @nutritionInvalidFood.
  ///
  /// In en, this message translates to:
  /// **'Check the name and the values per 100 g.'**
  String get nutritionInvalidFood;

  /// No description provided for @nutritionArchiveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from your foods? Past entries stay.'**
  String nutritionArchiveQuestion(String name);

  /// No description provided for @nutritionByWeight.
  ///
  /// In en, this message translates to:
  /// **'By weight'**
  String get nutritionByWeight;

  /// No description provided for @nutritionLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get nutritionLess;

  /// No description provided for @nutritionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get nutritionMore;

  /// No description provided for @nutritionApprox.
  ///
  /// In en, this message translates to:
  /// **'approximate'**
  String get nutritionApprox;

  /// No description provided for @nutritionMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get nutritionMoveTo;

  /// No description provided for @todayMix.
  ///
  /// In en, this message translates to:
  /// **'Today\'s mix'**
  String get todayMix;

  /// No description provided for @todayBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get todayBalance;

  /// No description provided for @todayBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Average of the 4 channels'**
  String get todayBalanceHint;

  /// No description provided for @todayWorkoutDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get todayWorkoutDone;

  /// No description provided for @todayWorkoutActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get todayWorkoutActive;

  /// No description provided for @todayWorkoutNone.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get todayWorkoutNone;

  /// No description provided for @todayOpenChannel.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String todayOpenChannel(String name);

  /// No description provided for @motivationTitle.
  ///
  /// In en, this message translates to:
  /// **'Card of the day'**
  String get motivationTitle;

  /// No description provided for @motivationQuote.
  ///
  /// In en, this message translates to:
  /// **'Thought'**
  String get motivationQuote;

  /// No description provided for @motivationChallenge.
  ///
  /// In en, this message translates to:
  /// **'Mini challenge'**
  String get motivationChallenge;

  /// No description provided for @motivationFact.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get motivationFact;

  /// No description provided for @motivationData.
  ///
  /// In en, this message translates to:
  /// **'From your data'**
  String get motivationData;

  /// No description provided for @motivationLookback.
  ///
  /// In en, this message translates to:
  /// **'Looking back'**
  String get motivationLookback;

  /// No description provided for @motivationCelebration.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get motivationCelebration;

  /// No description provided for @challengeComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get challengeComplete;

  /// No description provided for @challengeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get challengeCompleted;

  /// No description provided for @challengeEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get challengeEasy;

  /// No description provided for @challengeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get challengeMedium;

  /// No description provided for @factNote.
  ///
  /// In en, this message translates to:
  /// **'General information, not medical advice.'**
  String get factNote;

  /// No description provided for @emptyNoSignal.
  ///
  /// In en, this message translates to:
  /// **'No signal'**
  String get emptyNoSignal;

  /// No description provided for @exerciseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or add your own exercise with the button below.'**
  String get exerciseSearchHint;

  /// No description provided for @nutritionFrequentEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pads yet'**
  String get nutritionFrequentEmptyTitle;

  /// No description provided for @nutritionNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different spelling, or create your own food below.'**
  String get nutritionNoResultsHint;

  /// No description provided for @settingsProfileGoals.
  ///
  /// In en, this message translates to:
  /// **'Profile & goals'**
  String get settingsProfileGoals;

  /// No description provided for @settingsHello.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String settingsHello(String name);

  /// No description provided for @unitsMetricKey.
  ///
  /// In en, this message translates to:
  /// **'KG · CM'**
  String get unitsMetricKey;

  /// No description provided for @unitsImperialKey.
  ///
  /// In en, this message translates to:
  /// **'LB · IN'**
  String get unitsImperialKey;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsAboutBody.
  ///
  /// In en, this message translates to:
  /// **'Workouts, nutrition, water, habits and body measurements on one console. Everything stays on your phone; no account, no internet needed.'**
  String get settingsAboutBody;

  /// No description provided for @settingsDataSource.
  ///
  /// In en, this message translates to:
  /// **'Food values: USDA FoodData Central (SR Legacy, CC0 public domain). Dishes are calculated from recipes.'**
  String get settingsDataSource;

  /// No description provided for @settingsFonts.
  ///
  /// In en, this message translates to:
  /// **'Typefaces: Geist and Geist Mono (SIL Open Font License 1.1).'**
  String get settingsFonts;

  /// No description provided for @settingsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This app does not give medical advice.'**
  String get settingsDisclaimer;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get settingsLicenses;

  /// No description provided for @profileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSection;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileName;

  /// No description provided for @profileOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get profileOptional;

  /// No description provided for @profileBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get profileBirthYear;

  /// No description provided for @profileHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get profileHeight;

  /// No description provided for @profileCurrentWeight.
  ///
  /// In en, this message translates to:
  /// **'Current weight'**
  String get profileCurrentWeight;

  /// No description provided for @profileCurrentWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Saved as your first weigh-in'**
  String get profileCurrentWeightHint;

  /// No description provided for @profileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some values look off. Check height, weight and birth year.'**
  String get profileInvalid;

  /// No description provided for @goalsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily goals'**
  String get goalsDaily;

  /// No description provided for @goalTargetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get goalTargetWeight;

  /// No description provided for @goalTargetWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no target'**
  String get goalTargetWeightHint;

  /// No description provided for @goalsCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories & macros'**
  String get goalsCalories;

  /// No description provided for @goalsCaloriesNote.
  ///
  /// In en, this message translates to:
  /// **'Calorie and macro goals live under GOALS on the Nutrition tab.'**
  String get goalsCaloriesNote;

  /// No description provided for @goalsOpenNutrition.
  ///
  /// In en, this message translates to:
  /// **'Open Nutrition'**
  String get goalsOpenNutrition;

  /// No description provided for @goalsFromToday.
  ///
  /// In en, this message translates to:
  /// **'New goals apply from today. Past days keep their old goals.'**
  String get goalsFromToday;

  /// No description provided for @easyDayInfo.
  ///
  /// In en, this message translates to:
  /// **'Streak protected'**
  String get easyDayInfo;

  /// No description provided for @easyDayScaleLabel.
  ///
  /// In en, this message translates to:
  /// **'On an easy day, goals drop to'**
  String get easyDayScaleLabel;

  /// No description provided for @easyDayPerMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Easy days per month'**
  String get easyDayPerMonthLabel;

  /// No description provided for @easyDaysPerMonthValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None} =1{1 per month} other{{count} per month}}'**
  String easyDaysPerMonthValue(int count);

  /// No description provided for @welcomeStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step}/{total}'**
  String welcomeStep(int step, int total);

  /// No description provided for @welcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeSkip;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get welcomeBack;

  /// No description provided for @welcomeNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get welcomeNext;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get welcomeStart;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mix your health.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Five channels on one console: workouts, nutrition, water, habits and body. Push the faders up a little every day. Everything stays on your phone.'**
  String get welcomeBody;

  /// No description provided for @welcomeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get welcomeReady;

  /// No description provided for @welcomeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get welcomeProfileTitle;

  /// No description provided for @welcomeProfileBody.
  ///
  /// In en, this message translates to:
  /// **'All optional. You can change these later in Settings.'**
  String get welcomeProfileBody;

  /// No description provided for @welcomeGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily goals'**
  String get welcomeGoalsTitle;

  /// No description provided for @welcomeGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'The channels on the Today tab fill up against these goals. Set calories later on the Nutrition tab.'**
  String get welcomeGoalsBody;

  /// Short CH4 label on mixer strips (Today tab, welcome LCD); must fit about 9 characters.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get channelHabitsShort;

  /// Shown under an invalid profile field with the allowed range.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String fieldRange(String min, String max);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
