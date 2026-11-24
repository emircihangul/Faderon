import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';

/// "1.750" / "1,750"
String formatMl(int ml, String locale) =>
    NumberFormat.decimalPattern(locale).format(ml);

/// "10" / "2,5"
String formatHabitValue(double v, String locale) =>
    NumberFormat('#,##0.#', locale).format(v);

/// Günün dakikası → "07:05".
String formatTimeOfDay(int minutes) {
  final m = ((minutes % 1440) + 1440) % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:'
      '${(m % 60).toString().padLeft(2, '0')}';
}

/// Dakika → "7s 30dk" / "7h 30m".
String formatDuration(AppLocalizations l10n, int minutes) =>
    l10n.hoursMinutes(minutes ~/ 60, minutes % 60);

/// Yatış → kalkış süresi (dakika). Gece yarısını geçer: 23:40 → 07:10 = 450.
int sleepMinutes(int bed, int wake) => ((wake - bed) % 1440 + 1440) % 1440;

String sleepQualityLabel(AppLocalizations l10n, int q) => switch (q) {
      1 => l10n.sleepQuality1,
      2 => l10n.sleepQuality2,
      3 => l10n.sleepQuality3,
      4 => l10n.sleepQuality4,
      _ => l10n.sleepQuality5,
    };
