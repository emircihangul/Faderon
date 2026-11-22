// Antrenman ekranlarında sayı/süre/set biçimlendirme (saf Dart, test edilebilir).

import 'package:intl/intl.dart';

import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../data/session_models.dart';

/// "01:05" / "1:02:03".
String formatClock(Duration d) {
  final total = d.inSeconds.abs();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// Sade sayı: "82,5" (tr) / "82.5" (en); en fazla 1 ondalık.
String formatNumber(double v, String locale) =>
    NumberFormat('#,##0.#', locale).format(v);

String weightUnit(UnitSystem u) => u == UnitSystem.metric ? 'kg' : 'lb';

/// kg → seçili birimdeki değer.
double displayWeight(double kg, UnitSystem u) =>
    u == UnitSystem.metric ? kg : kgToLb(kg);

/// Ağırlık düğmesinin çentiği: 2,5 kg / 5 lb.
double weightStep(UnitSystem u) => u == UnitSystem.metric ? 2.5 : 5;

double weightMax(UnitSystem u) => u == UnitSystem.metric ? 500 : 1100;

/// Sekans hücresi için kısa metin: "80×8", "×12", "0:45", "2,5km".
String formatSetShort(
    SetEntry s, ExerciseTracking t, UnitSystem u, String locale) {
  switch (t) {
    case ExerciseTracking.weightReps:
    case ExerciseTracking.reps:
      final w = s.weightKg;
      final reps = s.reps ?? 0;
      if (w == null || w == 0) return '×$reps';
      return '${formatNumber(displayWeight(w, u), locale)}×$reps';
    case ExerciseTracking.duration:
      return formatShortClock(s.durationSec ?? 0);
    case ExerciseTracking.distanceDuration:
      return '${formatNumber((s.distanceM ?? 0) / 1000, locale)}km';
  }
}

/// Liste/detay için uzun metin: "80 kg × 8", "12 tekrar", "0:45", "2,5 km · 12:30".
/// [repsWord]: çevrilmiş "tekrar" kelimesi.
String formatSetLong(SetEntry s, ExerciseTracking t, UnitSystem u,
    String locale, String repsWord) {
  switch (t) {
    case ExerciseTracking.weightReps:
    case ExerciseTracking.reps:
      final w = s.weightKg;
      final reps = s.reps ?? 0;
      if (w == null || w == 0) return '$reps $repsWord';
      return '${formatNumber(displayWeight(w, u), locale)} ${weightUnit(u)} × $reps';
    case ExerciseTracking.duration:
      return formatShortClock(s.durationSec ?? 0);
    case ExerciseTracking.distanceDuration:
      final km = formatNumber((s.distanceM ?? 0) / 1000, locale);
      final sec = s.durationSec;
      return sec == null ? '$km km' : '$km km · ${formatShortClock(sec)}';
  }
}

/// "0:45", "1:30", "1:02:03" (başta sıfır yok).
String formatShortClock(int sec) {
  final h = sec ~/ 3600;
  final m = (sec % 3600) ~/ 60;
  final s = sec % 60;
  final ss = s.toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$ss';
  return '$m:$ss';
}

/// Süre etiketi (geçmiş listesi): "1 sa 05 dk" yerine sade "65 dk".
int durationMinutes(Duration d) => (d.inSeconds / 60).round();
