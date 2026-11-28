import '../../../core/db/enums.dart';

/// Tamamlanmış bir set. Hangi alanların dolu olduğu egzersizin
/// [ExerciseTracking]'ine bağlı; hepsi metrik (kg, sn, m).
class SetEntry {
  const SetEntry({
    required this.id,
    required this.setIndex,
    this.reps,
    this.weightKg,
    this.durationSec,
    this.distanceM,
    required this.completedAt,
  });

  final String id;
  final int setIndex;
  final int? reps;
  final double? weightKg;
  final int? durationSec;
  final double? distanceM;
  final DateTime completedAt;

  /// Hacim katkısı (kg × tekrar). Ağırlık ya da tekrar yoksa 0.
  double get volumeKg => (weightKg ?? 0) * (reps ?? 0);
}

/// Antrenmandaki bir egzersiz ve setleri.
class SessionExercise {
  const SessionExercise({
    required this.workoutExerciseId,
    required this.exerciseId,
    required this.name,
    required this.tracking,
    required this.sets,
  });

  final String workoutExerciseId;
  final String exerciseId;
  final String name;
  final ExerciseTracking tracking;
  final List<SetEntry> sets;
}

/// Bir antrenman (devam eden ya da bitmiş).
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.day,
    required this.exercises,
  });

  final String id;
  final DateTime startedAt;

  /// null → devam ediyor.
  final DateTime? endedAt;
  final String day;
  final List<SessionExercise> exercises;

  bool get isActive => endedAt == null;

  int get setCount => exercises.fold(0, (n, e) => n + e.sets.length);

  double get volumeKg => exercises.fold(
      0.0, (v, e) => v + e.sets.fold(0.0, (w, s) => w + s.volumeKg));

  /// Bitmişse toplam süre, devam ediyorsa [now]'a kadar geçen süre.
  Duration duration([DateTime? now]) =>
      (endedAt ?? now ?? DateTime.now()).difference(startedAt);
}

/// Bir egzersizin önceki antrenmanlardaki geçmişi.
class ExerciseHistory {
  const ExerciseHistory({this.lastDate, this.lastSets = const [], this.bestWeightKg});

  /// "Geçen sefer"in tarihi; hiç yapılmadıysa null.
  final DateTime? lastDate;
  final List<SetEntry> lastSets;

  /// Rekor (en yüksek ağırlık, kg).
  final double? bestWeightKg;

  static const empty = ExerciseHistory();
}

/// Bitirilmesi unutulmuş antrenman (son hareketin üzerinden uzun süre geçmiş).
class StaleWorkout {
  const StaleWorkout({
    required this.id,
    required this.startedAt,
    required this.lastSetAt,
    required this.setCount,
  });

  final String id;
  final DateTime startedAt;

  /// Son tamamlanan setin saati; hiç set yoksa null.
  final DateTime? lastSetAt;
  final int setCount;
}
