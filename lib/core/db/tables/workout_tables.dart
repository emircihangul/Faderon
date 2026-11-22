import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Egzersizler: hazır (seed) + kullanıcının eklediği.
/// Hazır egzersizin adı [ExerciseTranslations]'tan, kullanıcınınki
/// [customName]'den gelir.
@DataClassName('ExerciseRow')
class Exercises extends Table with SyncColumns {
  TextColumn get customName => text().nullable()();
  TextColumn get primaryMuscle => textEnum<MuscleGroup>()();
  TextColumn get equipment => textEnum<Equipment>()();
  TextColumn get tracking => textEnum<ExerciseTracking>()
      .withDefault(Constant(ExerciseTracking.weightReps.name))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  /// Arşivlenen egzersiz listede görünmez ama geçmiş antrenmanlarda kalır.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hazır egzersiz adları, dil başına bir satır.
@DataClassName('ExerciseTranslationRow')
class ExerciseTranslations extends Table {
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get locale => text()();
  TextColumn get name => text()();

  /// Aramada eşleşen diğer adlar, virgülle: "düz bench, göğüs press".
  TextColumn get searchAliases => text().nullable()();

  @override
  Set<Column> get primaryKey => {exerciseId, locale};
}

@DataClassName('WorkoutRow')
class Workouts extends Table with SyncColumns {
  IntColumn get startedAt => integer()();

  /// null → antrenman hâlâ devam ediyor.
  IntColumn get endedAt => integer().nullable()();

  /// 'YYYY-MM-DD' (başladığı yerel gün).
  TextColumn get day => text()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutExerciseRow')
class WorkoutExercises extends Table with SyncColumns {
  TextColumn get workoutId =>
      text().references(Workouts, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get orderIndex => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Setler. Hangi alanların dolu olduğu egzersizin [ExerciseTracking]'ine göre
/// değişir; hepsi metrik (kg, sn, m).
@DataClassName('WorkoutSetRow')
class WorkoutSets extends Table with SyncColumns {
  TextColumn get workoutExerciseId =>
      text().references(WorkoutExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get setIndex => integer()();
  IntColumn get reps => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get durationSec => integer().nullable()();
  RealColumn get distanceM => real().nullable()();
  BoolColumn get isWarmup => boolean().withDefault(const Constant(false))();

  /// null → set henüz tamamlanmadı (planlanmış).
  IntColumn get completedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hazır içeriğin hangi sürümünün yüklendiği ('exercises' → 1 ...).
@DataClassName('SeedVersionRow')
class SeedVersions extends Table {
  TextColumn get name => text()();
  IntColumn get version => integer()();

  @override
  Set<Column> get primaryKey => {name};
}
