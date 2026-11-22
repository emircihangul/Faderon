import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/database_provider.dart';
import 'session_models.dart';
import 'workout_models.dart';
import 'workout_repository.dart';

part 'workout_providers.g.dart';

@Riverpod(keepAlive: true)
WorkoutRepository workoutRepository(Ref ref) =>
    WorkoutRepository(ref.watch(appDatabaseProvider).workoutDao);

/// [locale]: ekranda kullanılan dil kodu ('tr' / 'en').
@riverpod
Stream<List<ExerciseItem>> exerciseList(Ref ref, String locale) =>
    ref.watch(workoutRepositoryProvider).watchExercises(locale);

/// Devam eden antrenman (yoksa null).
@riverpod
Stream<WorkoutSession?> activeWorkout(Ref ref, String locale) =>
    ref.watch(workoutRepositoryProvider).watchActiveWorkout(locale);

/// Bitmiş antrenmanlar, yeniden eskiye.
@riverpod
Stream<List<WorkoutSession>> workoutHistory(Ref ref, String locale) =>
    ref.watch(workoutRepositoryProvider).watchHistory(locale);

/// Tek antrenman (geçmiş detayı).
@riverpod
Stream<WorkoutSession?> workoutDetail(Ref ref, String id, String locale) =>
    ref.watch(workoutRepositoryProvider).watchWorkout(id, locale);

/// Egzersizin "geçen sefer"i ve rekoru.
@riverpod
Future<ExerciseHistory> exerciseHistory(Ref ref, String exerciseId) =>
    ref.watch(workoutRepositoryProvider).exerciseHistory(exerciseId);
