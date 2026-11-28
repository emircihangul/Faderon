import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../utils/dates.dart';
import '../utils/units.dart';
import 'daos/body_dao.dart';
import 'daos/habits_dao.dart';
import 'daos/motivation_dao.dart';
import 'daos/nutrition_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/workout_dao.dart';
import 'enums.dart';
import 'tables/body_tables.dart';
import 'tables/common.dart';
import 'tables/common_tables.dart';
import 'tables/habit_tables.dart';
import 'tables/motivation_tables.dart';
import 'tables/nutrition_tables.dart';
import 'tables/workout_tables.dart';

export 'tables/body_tables.dart';
export 'tables/common_tables.dart';
export 'tables/habit_tables.dart';
export 'tables/motivation_tables.dart';
export 'tables/nutrition_tables.dart';
export 'tables/workout_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfile,
    Goals,
    EasyDays,
    // Antrenman (v2)
    Exercises,
    ExerciseTranslations,
    Workouts,
    WorkoutExercises,
    WorkoutSets,
    SeedVersions,
    // Vücut + Su + Alışkanlıklar + Uyku (v4)
    BodyMeasurements,
    WaterLogs,
    Habits,
    HabitLogs,
    SleepLogs,
    // Beslenme (v5)
    Foods,
    FoodTranslations,
    FoodPortions,
    PortionUnits,
    PortionUnitTranslations,
    MealEntries,
    // Günlük motivasyon (v6)
    DailyMotivation,
    Milestones,
  ],
  daos: [
    SettingsDao,
    WorkoutDao,
    BodyDao,
    HabitsDao,
    NutritionDao,
    MotivationDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Testlerde `AppDatabase(NativeDatabase.memory())` verilebilir.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(name: 'app_db');

  /// Her şema değişikliğinde 1 artır ve migration'a adım ekle.
  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Tek satırlık profil hep var olsun.
          await into(userProfile).insert(UserProfileCompanion.insert());
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: antrenman modülü
            await m.createTable(exercises);
            await m.createTable(exerciseTranslations);
            await m.createTable(workouts);
            await m.createTable(workoutExercises);
            await m.createTable(workoutSets);
            await m.createTable(seedVersions);
          }
          if (from < 3) {
            // v3: tema tercihi
            await m.addColumn(userProfile, userProfile.themePreference);
          }
          if (from < 4) {
            // v4: vücut ölçüleri, su, alışkanlıklar, uyku
            await m.createTable(bodyMeasurements);
            await m.createTable(waterLogs);
            await m.createTable(habits);
            await m.createTable(habitLogs);
            await m.createTable(sleepLogs);
          }
          if (from < 5) {
            // v5: beslenme
            await m.createTable(foods);
            await m.createTable(foodTranslations);
            await m.createTable(portionUnits);
            await m.createTable(portionUnitTranslations);
            await m.createTable(foodPortions);
            await m.createTable(mealEntries);
          }
          if (from < 6) {
            // v6: günlük motivasyon kartı + kutlamalar
            await m.createTable(dailyMotivation);
            await m.createTable(milestones);
          }
          if (from < 7) {
            // v7: ilk açılış ekranı. Uygulamayı zaten kullananlara bir daha
            // gösterilmesin diye profilin oluşturulma zamanı yazılır.
            await m.addColumn(userProfile, userProfile.onboardingDoneAt);
            await customStatement(
                'UPDATE user_profile SET onboarding_done_at = created_at');
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
