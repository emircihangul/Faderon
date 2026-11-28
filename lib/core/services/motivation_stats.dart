/// Motivasyon kartları için antrenman hesapları: saf Dart.
library;

/// Bitmiş bir antrenmandaki ağırlıklı set (ısınma hariç).
typedef LiftSet = ({
  String exerciseId,
  String workoutId,
  String day,
  int startedAt,
  double weightKg,
  int reps,
});

/// [from]–[to] günleri arasındaki (ikisi dahil) setlerde egzersiz başına en
/// yüksek ağırlık.
Map<String, double> bestWeights(Iterable<LiftSet> sets,
    {String? from, required String to}) {
  final best = <String, double>{};
  for (final s in sets) {
    if (from != null && s.day.compareTo(from) < 0) continue;
    if (s.day.compareTo(to) > 0) continue;
    final b = best[s.exerciseId];
    if (b == null || s.weightKg > b) best[s.exerciseId] = s.weightKg;
  }
  return best;
}

/// Hacim (kg × tekrar) toplamı, [from]–[to] arası.
double volumeBetween(Iterable<LiftSet> sets, String from, String to) {
  var v = 0.0;
  for (final s in sets) {
    if (s.day.compareTo(from) >= 0 && s.day.compareTo(to) <= 0) {
      v += s.weightKg * s.reps;
    }
  }
  return v;
}

/// "Önce / şimdi" karşılaştırması: iki dönemde de yapılmış ve şimdi daha
/// ağır kaldırılan egzersizlerden oransal olarak en çok gelişeni.
({String exerciseId, double thenKg, double nowKg})? liftLookback(
  Iterable<LiftSet> sets, {
  String? thenFrom,
  required String thenTo,
  required String nowFrom,
  required String nowTo,
}) {
  final then = bestWeights(sets, from: thenFrom, to: thenTo);
  final now = bestWeights(sets, from: nowFrom, to: nowTo);
  ({String exerciseId, double thenKg, double nowKg})? best;
  var bestGain = 0.0;
  for (final e in now.entries) {
    final t = then[e.key];
    if (t == null || t <= 0 || e.value <= t + 1e-9) continue;
    final gain = (e.value - t) / t;
    if (best == null ||
        gain > bestGain ||
        (gain == bestGain && e.key.compareTo(best.exerciseId) < 0)) {
      best = (exerciseId: e.key, thenKg: t, nowKg: e.value);
      bestGain = gain;
    }
  }
  return best;
}

/// [since] gününden (dahil) bu yana bitmiş bir antrenmanda kırılan rekor:
/// egzersizin o antrenmandaki en ağır seti, daha önceki tüm antrenmanlardaki
/// en ağır setten ağırsa. İlk kez yapılan egzersiz rekor sayılmaz. En yeni
/// antrenman önce bakılır.
({String exerciseId, String workoutId, double weightKg})? newRecord(
    List<LiftSet> sets,
    {required String since}) {
  // Antrenman başına egzersiz → en ağır.
  final byWorkout = <String, (int, String, Map<String, double>)>{};
  for (final s in sets) {
    final entry =
        byWorkout.putIfAbsent(s.workoutId, () => (s.startedAt, s.day, <String, double>{}));
    final m = entry.$3;
    final b = m[s.exerciseId];
    if (b == null || s.weightKg > b) m[s.exerciseId] = s.weightKg;
  }
  final recent = [
    for (final e in byWorkout.entries)
      if (e.value.$2.compareTo(since) >= 0) e,
  ]..sort((a, b) => b.value.$1.compareTo(a.value.$1));

  for (final w in recent) {
    final ids = w.value.$3.keys.toList()..sort();
    for (final ex in ids) {
      final weight = w.value.$3[ex]!;
      double? before;
      for (final s in sets) {
        if (s.exerciseId != ex || s.startedAt >= w.value.$1) continue;
        if (before == null || s.weightKg > before) before = s.weightKg;
      }
      if (before != null && weight > before + 1e-9) {
        return (exerciseId: ex, workoutId: w.key, weightKg: weight);
      }
    }
  }
  return null;
}
