import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/database_provider.dart';
import 'habit_models.dart';
import 'habits_repository.dart';

part 'habits_providers.g.dart';

@Riverpod(keepAlive: true)
HabitsRepository habitsRepository(Ref ref) =>
    HabitsRepository(ref.watch(appDatabaseProvider).habitsDao);

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).
@riverpod
Stream<WaterStatus> waterStatus(Ref ref, String day) =>
    ref.watch(habitsRepositoryProvider).watchWater(day);

@riverpod
Stream<List<HabitStatus>> habitStatuses(Ref ref, String day) =>
    ref.watch(habitsRepositoryProvider).watchHabits(day);

@riverpod
Stream<SleepStatus> sleepStatus(Ref ref, String day) =>
    ref.watch(habitsRepositoryProvider).watchSleep(day);

/// Zor gün durumu ve bu ayki hak.
@riverpod
Stream<EasyDayStatus> easyDayStatus(Ref ref, String day) =>
    ref.watch(habitsRepositoryProvider).watchEasyDay(day);
