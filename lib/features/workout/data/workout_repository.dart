import '../../../core/db/app_database.dart';
import '../../../core/db/daos/workout_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/search.dart';
import 'session_models.dart';
import 'workout_models.dart';

class WorkoutRepository {
  WorkoutRepository(this._dao);

  final WorkoutDao _dao;

  /// Seçili dildeki adlarla, alfabetik sıralı egzersiz listesi.
  Stream<List<ExerciseItem>> watchExercises(String locale) =>
      _dao.watchExercises(locale).map((rows) {
        final items = [
          for (final (e, local, fallback) in rows)
            ExerciseItem(
              id: e.id,
              name: e.customName ?? local?.name ?? fallback?.name ?? '?',
              searchAliases: e.isCustom
                  ? null
                  : (local?.searchAliases ?? fallback?.searchAliases),
              muscle: e.primaryMuscle,
              equipment: e.equipment,
              tracking: e.tracking,
              isCustom: e.isCustom,
            ),
        ];
        items.sort(
            (a, b) => foldForSearch(a.name).compareTo(foldForSearch(b.name)));
        return items;
      });

  Future<String> addCustomExercise({
    required String name,
    required MuscleGroup muscle,
    required Equipment equipment,
    required ExerciseTracking tracking,
  }) =>
      _dao.insertCustomExercise(
        name: name.trim(),
        muscle: muscle,
        equipment: equipment,
        tracking: tracking,
      );

  Future<void> archiveExercise(String id) => _dao.archiveExercise(id);

  // ---------- Antrenman oturumu ----------

  /// Devam eden antrenman (yoksa null). Set eklenince/silinince güncellenir.
  Stream<WorkoutSession?> watchActiveWorkout(String locale) =>
      _dao.watchWorkoutData(() async {
        final w = await _dao.activeWorkout();
        if (w == null) return null;
        return (await _sessions([w], locale)).single;
      });

  Stream<WorkoutSession?> watchWorkout(String id, String locale) =>
      _dao.watchWorkoutData(() async {
        final w = await _dao.workoutById(id);
        if (w == null) return null;
        return (await _sessions([w], locale)).single;
      });

  /// Bitmiş antrenmanlar, yeniden eskiye.
  Stream<List<WorkoutSession>> watchHistory(String locale, {int limit = 100}) =>
      _dao.watchWorkoutData(() async =>
          _sessions(await _dao.finishedWorkouts(limit: limit), locale));

  Future<List<WorkoutSession>> _sessions(
      List<WorkoutRow> workouts, String locale) async {
    if (workouts.isEmpty) return [];
    final wes = await _dao.workoutExercisesOf(workouts.map((w) => w.id));
    final sets = await _dao.setsOf(wes.map((we) => we.id));
    final names =
        await _dao.exercisesByIds(wes.map((we) => we.exerciseId).toSet(), locale);

    final setsByWe = <String, List<SetEntry>>{};
    for (final s in sets) {
      (setsByWe[s.workoutExerciseId] ??= []).add(_set(s));
    }
    final exByWorkout = <String, List<SessionExercise>>{};
    for (final we in wes) {
      final ex = names[we.exerciseId];
      (exByWorkout[we.workoutId] ??= []).add(SessionExercise(
        workoutExerciseId: we.id,
        exerciseId: we.exerciseId,
        name: ex?.$2 ?? '?',
        tracking: ex?.$1.tracking ?? ExerciseTracking.weightReps,
        sets: setsByWe[we.id] ?? const [],
      ));
    }
    return [
      for (final w in workouts)
        WorkoutSession(
          id: w.id,
          startedAt: _time(w.startedAt),
          endedAt: w.endedAt == null ? null : _time(w.endedAt!),
          day: w.day,
          exercises: exByWorkout[w.id] ?? const [],
        ),
    ];
  }

  static DateTime _time(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();

  static SetEntry _set(WorkoutSetRow s) => SetEntry(
        id: s.id,
        setIndex: s.setIndex,
        reps: s.reps,
        weightKg: s.weightKg,
        durationSec: s.durationSec,
        distanceM: s.distanceM,
        completedAt: _time(s.completedAt ?? s.createdAt),
      );

  /// "Geçen sefer" + rekor. Sadece bitmiş antrenmanlara bakar, yani devam
  /// eden antrenman hesaba katılmaz.
  Future<ExerciseHistory> exerciseHistory(String exerciseId) async {
    final last = await _dao.lastPerformance(exerciseId);
    final best = await _dao.bestWeightKg(exerciseId);
    return ExerciseHistory(
      lastDate: last == null ? null : _time(last.$1.startedAt),
      lastSets: last == null ? const [] : [for (final s in last.$2) _set(s)],
      bestWeightKg: best,
    );
  }

  Future<String> startWorkout() => _dao.startWorkout();

  Future<String> addExercise(String workoutId, String exerciseId) =>
      _dao.addExerciseToWorkout(workoutId, exerciseId);

  Future<void> removeExercise(String workoutExerciseId) =>
      _dao.softDeleteWorkoutExercise(workoutExerciseId);

  Future<String> logSet(
    String workoutExerciseId, {
    int? reps,
    double? weightKg,
    int? durationSec,
    double? distanceM,
  }) =>
      _dao.insertCompletedSet(
        workoutExerciseId,
        reps: reps,
        weightKg: weightKg,
        durationSec: durationSec,
        distanceM: distanceM,
      );

  Future<void> deleteSet(String setId) => _dao.softDeleteSet(setId);

  Future<void> finishWorkout(String workoutId) => _dao.finishWorkout(workoutId);

  /// Son hareketinden (son set, set yoksa başlangıç) bu kadar süre geçmiş
  /// açık antrenman "unutulmuş" sayılır.
  static const staleAfter = Duration(hours: 6);

  /// Unutulmuş açık antrenman varsa onu döner (uygulama açılınca sorulur).
  Future<StaleWorkout?> staleWorkout({DateTime? now}) async {
    final w = await _dao.activeWorkout();
    if (w == null) return null;
    final exercises = await _dao.workoutExercisesOf([w.id]);
    final sets = await _dao.setsOf([for (final e in exercises) e.id]);
    int? lastSet;
    for (final s in sets) {
      final t = s.completedAt!;
      if (lastSet == null || t > lastSet) lastSet = t;
    }
    final lastActivity = lastSet ?? w.startedAt;
    final nowMs = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
    if (nowMs - lastActivity < staleAfter.inMilliseconds) return null;
    return StaleWorkout(
      id: w.id,
      startedAt: _time(w.startedAt),
      lastSetAt: lastSet == null ? null : _time(lastSet),
      setCount: sets.length,
    );
  }

  /// Unutulan antrenmanı kapatır: set varsa son setin saatiyle bitirir
  /// (süre gerçekçi kalsın), hiç set yoksa siler.
  Future<void> closeStaleWorkout(StaleWorkout w) => w.lastSetAt == null
      ? _dao.softDeleteWorkout(w.id)
      : _dao.finishWorkout(w.id,
          endedAt: w.lastSetAt!.toUtc().millisecondsSinceEpoch);

  /// Devam eden antrenmanı (ör. hiç set yoksa) ya da geçmişteki bir
  /// antrenmanı siler.
  Future<void> deleteWorkout(String workoutId) =>
      _dao.softDeleteWorkout(workoutId);
}
