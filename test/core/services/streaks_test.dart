import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/services/goal_progress.dart';
import 'package:faderon/core/services/streaks.dart';
import 'package:faderon/core/utils/dates.dart';

void main() {
  const today = '2026-11-23';
  const since = '2026-11-01';

  StreakResult streak(Set<String> done, {Set<String> easy = const {}}) =>
      computeStreak(
          today: today, since: since, succeeded: done.contains, easyDays: easy);

  group('computeStreak', () {
    test('art arda 3 gün, bugün dahil', () {
      final r = streak({'2026-11-21', '2026-11-22', today});
      expect(r.current, 3);
      expect(r.best, 3);
      expect(r.todayDone, isTrue);
    });

    test('bugün henüz yapılmadıysa seri bozulmaz', () {
      final r = streak({'2026-11-21', '2026-11-22'});
      expect(r.current, 2);
      expect(r.todayDone, isFalse);
    });

    test('normal günde kaçırmak seriyi sıfırlar', () {
      final r = streak({'2026-11-19', '2026-11-20', '2026-11-22'});
      expect(r.current, 1);
      expect(r.best, 2);
    });

    test('zor günde kaçırmak seriyi bozmaz ama saymaz', () {
      final r = streak({'2026-11-20', '2026-11-22', today},
          easy: {'2026-11-21'});
      expect(r.current, 3);
    });

    test('zor günde tutturulan gün sayılır', () {
      final r = streak({'2026-11-21', '2026-11-22'}, easy: {'2026-11-22'});
      expect(r.current, 2);
    });

    test('since bugünden sonraysa sıfır', () {
      final r = computeStreak(
          today: today, since: '2026-11-24', succeeded: (_) => true);
      expect(r.current, 0);
      expect(r.best, 0);
    });

    test('ay sınırını geçer', () {
      final r = computeStreak(
        today: '2026-11-02',
        since: '2026-10-30',
        succeeded: (_) => true,
      );
      expect(r.current, 4);
    });

    test('hiç kayıt yok', () {
      final r = streak({});
      expect(r.current, 0);
      expect(r.best, 0);
    });
  });

  group('goal_progress', () {
    final history = [('2026-11-01', 2000.0), ('2026-11-15', 2500.0)];

    test('goalValueOn: o gün geçerli hedef', () {
      expect(goalValueOn(history, '2026-10-31'), isNull);
      expect(goalValueOn(history, '2026-11-01'), 2000);
      expect(goalValueOn(history, '2026-11-14'), 2000);
      expect(goalValueOn(history, '2026-11-15'), 2500);
      expect(goalValueOn(history, today), 2500);
      expect(goalValueOn(const [], today), isNull);
    });

    test('scaledTarget ve meetsTarget', () {
      expect(scaledTarget(2500, easy: true, scale: 0.5), 1250);
      expect(scaledTarget(2500, easy: false, scale: 0.5), 2500);
      expect(meetsTarget(1250, 1250), isTrue);
      expect(meetsTarget(1249, 1250), isFalse);
      expect(meetsTarget(1, 0), isTrue);
      expect(meetsTarget(0, 0), isFalse);
    });
  });

  group('gün yardımcıları', () {
    test('addDays ay / yıl sınırı', () {
      expect(addDays('2026-03-31', 1), '2026-04-01');
      expect(addDays('2026-01-01', -1), '2025-12-31');
      expect(addDays('2028-02-28', 1), '2028-02-29');
    });

    test('daysBetween iki uç dahil', () {
      expect(daysBetween('2026-11-29', '2026-12-02').toList(),
          ['2026-11-29', '2026-11-30', '2026-12-01', '2026-12-02']);
      expect(daysBetween(today, today).toList(), [today]);
      expect(daysBetween('2026-11-24', today), isEmpty);
    });
  });
}
