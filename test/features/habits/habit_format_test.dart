import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/habits/presentation/add_habit_sheet.dart';
import 'package:gym_app/features/habits/presentation/habit_format.dart';
import 'package:gym_app/features/habits/presentation/sleep_dial.dart';
import 'package:gym_app/features/habits/presentation/sleep_screen.dart';

void main() {
  test('uyku süresi gece yarısını geçer', () {
    expect(sleepMinutes(23 * 60 + 40, 7 * 60 + 10), 450);
    expect(sleepMinutes(1 * 60, 9 * 60), 480);
    expect(sleepMinutes(7 * 60, 7 * 60), 0);
  });

  test('saat biçimi', () {
    expect(formatTimeOfDay(7 * 60 + 5), '07:05');
    expect(formatTimeOfDay(-15), '23:45');
    expect(formatTimeOfDay(1440 + 30), '00:30');
  });

  test('ml ve alışkanlık değeri biçimi', () {
    expect(formatMl(1750, 'tr'), '1.750');
    expect(formatMl(1750, 'en'), '1,750');
    expect(formatHabitValue(2.5, 'tr'), '2,5');
    expect(formatHabitValue(20, 'tr'), '20');
  });

  test('kadran: nokta → 5 dakikalık adım', () {
    const size = 200.0;
    expect(SleepDial.minutesAt(const Offset(100, 0), size), 0);
    expect(SleepDial.minutesAt(const Offset(200, 100), size), 360);
    expect(SleepDial.minutesAt(const Offset(100, 200), size), 720);
    expect(SleepDial.minutesAt(const Offset(0, 100), size), 1080);
    expect(SleepDial.minutesAt(const Offset(99, 0), size) % 5, 0);
  });

  test('kadran: saat üstü mesafe', () {
    expect(SleepDial.distance(23 * 60, 1 * 60), 120);
    expect(SleepDial.distance(6 * 60, 18 * 60), 720);
  });

  test('yatış/kalkış → tarih', () {
    final (bed, wake) =
        SleepScreen.toDateTimes('2026-11-23', 23 * 60 + 40, 7 * 60 + 10);
    expect(bed, DateTime(2026, 11, 22, 23, 40));
    expect(wake, DateTime(2026, 11, 23, 7, 10));

    final (bed2, wake2) = SleepScreen.toDateTimes('2026-12-01', 60, 8 * 60);
    expect(bed2, DateTime(2026, 12, 1, 1, 0));
    expect(wake2, DateTime(2026, 12, 1, 8, 0));

    final (bed3, _) = SleepScreen.toDateTimes('2026-12-01', 23 * 60, 7 * 60);
    expect(bed3, DateTime(2026, 11, 30, 23, 0));
  });

  test('sayı girişi', () {
    expect(AddHabitSheet.parseNumber('2,5'), 2.5);
    expect(AddHabitSheet.parseNumber(' 20 '), 20);
    expect(AddHabitSheet.parseNumber('abc'), isNull);
  });
}
