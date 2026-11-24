import '../utils/dates.dart';

/// Seri (streak) sonucu.
class StreakResult {
  const StreakResult({
    required this.current,
    required this.best,
    required this.todayDone,
  });

  static const zero = StreakResult(current: 0, best: 0, todayDone: false);

  /// Bugüne kadar süren seri (bugün henüz yapılmadıysa dünkü değer).
  final int current;

  /// [since]'ten bu yana en uzun seri.
  final int best;
  final bool todayDone;

  @override
  String toString() =>
      'StreakResult(current: $current, best: $best, todayDone: $todayDone)';
}

/// Seri hesabı. Veritabanından bağımsız; her gün için [succeeded] sorulur.
///
/// Kurallar:
/// - Başarılı gün seriyi 1 artırır.
/// - Normal bir günde başarısızlık seriyi sıfırlar.
/// - Zor günde ([easyDays]) başarısızlık seriyi bozmaz ama artırmaz da.
///   (Zor günde hedef zaten küçülür; o küçük hedef tutturulursa gün sayılır.)
/// - Bugün henüz bitmedi: bugün başarısızsa seri bozulmaz, dünkü değerde kalır.
///
/// [since]'ten önceki günlere bakılmaz (ör. alışkanlığın eklendiği gün).
StreakResult computeStreak({
  required String today,
  required String since,
  required bool Function(String day) succeeded,
  Set<String> easyDays = const {},
}) {
  if (since.compareTo(today) > 0) return StreakResult.zero;
  var run = 0;
  var best = 0;
  for (final day in daysBetween(since, today)) {
    if (succeeded(day)) {
      run++;
      if (run > best) best = run;
    } else if (!easyDays.contains(day) && day != today) {
      run = 0;
    }
  }
  return StreakResult(current: run, best: best, todayDone: succeeded(today));
}
