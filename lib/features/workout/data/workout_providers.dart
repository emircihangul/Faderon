import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/database_provider.dart';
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
