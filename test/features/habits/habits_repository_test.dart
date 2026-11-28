import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/utils/dates.dart';
import 'package:gym_app/features/habits/data/habit_models.dart';
import 'package:gym_app/features/habits/data/habits_repository.dart';

void main() {
  const today = '2026-11-23';

  DateTime at(String day, [int hour = 9, int minute = 0]) {
    final d = parseDayKey(day);
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  late AppDatabase db;
  late HabitsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = HabitsRepository(db.habitsDao, clock: () => at(today));
  });
  tearDown(() => db.close());

  Future<void> markEasy(String day) => db
      .into(db.easyDays)
      .insert(EasyDaysCompanion.insert(day: day, createdAt: 0));

  Future<WaterStatus> water() => repo.watchWater(today).first;
  Future<List<HabitStatus>> habits() => repo.watchHabits(today).first;
  Future<SleepStatus> sleep() => repo.watchSleep(today).first;

  group('su', () {
    test('ekle, toplam, geri al', () async {
      var s = await water();
      expect(s.totalMl, 0);
      expect(s.goalMl, 2500);
      expect(s.week, hasLength(7));

      await repo.addWater(500);
      await repo.addWater(250, at: at(today, 10));
      s = await water();
      expect(s.totalMl, 750);
      expect(s.entries.map((e) => e.amountMl), [500, 250]);
      expect(s.progress, closeTo(0.3, 1e-9));
      expect(s.reached, isFalse);

      expect(await repo.undoLastWater(today), isTrue);
      expect((await water()).totalMl, 500);
      expect(await repo.undoLastWater(today), isTrue);
      expect(await repo.undoLastWater(today), isFalse);
      expect((await water()).totalMl, 0);
    });

    test('hedef geçmişi ve seri', () async {
      await db.settingsDao
          .setGoal(GoalType.waterMl, 2000, from: '2026-11-01');
      for (final d in ['2026-11-20', '2026-11-21', '2026-11-22']) {
        await repo.addWater(2000, at: at(d));
      }
      await repo.addWater(1000);

      var s = await water();
      expect(s.goalMl, 2000);
      expect(s.streak.current, 3);
      expect(s.streak.todayDone, isFalse);
      expect(s.week.map((m) => m.done).toList(),
          [false, false, false, true, true, true, false]);

      await repo.addWater(1000, at: at(today, 15));
      s = await water();
      expect(s.reached, isTrue);
      expect(s.streak.current, 4);
      expect(s.streak.todayDone, isTrue);
    });

    test('zor gün: hedef yarıya iner, seri bozulmaz', () async {
      await repo.addWater(2500, at: at('2026-11-21'));
      await markEasy('2026-11-22'); // hiç su yok ama zor gün
      await markEasy(today);
      await repo.addWater(1300);

      final s = await water();
      expect(s.isEasyDay, isTrue);
      expect(s.baseGoalMl, 2500);
      expect(s.goalMl, 1250);
      expect(s.reached, isTrue);
      expect(s.streak.current, 2);
      expect(s.week[5].easy, isTrue);
    });

    test('geçersiz miktar', () {
      expect(() => repo.addWater(0), throwsArgumentError);
    });
  });

  group('alışkanlıklar', () {
    test('evet/hayır: işaretle ve geri al', () async {
      final id =
          await repo.addHabit(name: '  Vitamin ', kind: HabitKind.boolean);
      var h = (await habits()).single;
      expect(h.habit.name, 'Vitamin');
      expect(h.habit.target, isNull);
      expect(h.done, isFalse);
      expect(h.target, 1);

      await repo.toggleHabit(id, today);
      h = (await habits()).single;
      expect(h.done, isTrue);
      expect(h.value, 1);
      expect(h.streak.current, 1);
      expect(h.week.last.done, isTrue);

      await repo.toggleHabit(id, today);
      expect((await habits()).single.done, isFalse);
    });

    test('sayısal: adım, hedef, zor gün', () async {
      final id = await repo.addHabit(
        name: 'Kitap',
        kind: HabitKind.count,
        target: 20,
        unit: 'sayfa',
        step: 5,
      );
      await repo.stepHabit(id, today, up: true);
      await repo.stepHabit(id, today, up: true);
      var h = (await habits()).single;
      expect(h.value, 10);
      expect(h.target, 20);
      expect(h.done, isFalse);
      expect(h.habit.unit, 'sayfa');

      await markEasy(today);
      h = (await habits()).single;
      expect(h.target, 10);
      expect(h.done, isTrue);

      for (var i = 0; i < 3; i++) {
        await repo.stepHabit(id, today, up: false);
      }
      expect((await habits()).single.value, 0);
    });

    test('seri eklenme gününden önceki kayıtları saymaz', () async {
      final earlier =
          HabitsRepository(db.habitsDao, clock: () => at('2026-11-20'));
      final id =
          await earlier.addHabit(name: 'Esneme', kind: HabitKind.boolean);
      for (final d in [
        '2026-11-18',
        '2026-11-19',
        '2026-11-20',
        '2026-11-21',
        '2026-11-22',
      ]) {
        await repo.setHabitValue(id, d, 1);
      }
      final h = (await habits()).single;
      expect(h.streak.current, 3);
      expect(h.streak.best, 3);
      expect(h.done, isFalse);
    });

    test('sıra ve arşiv', () async {
      final a = await repo.addHabit(name: 'A', kind: HabitKind.boolean);
      await repo.addHabit(name: 'B', kind: HabitKind.boolean);
      expect((await habits()).map((h) => h.habit.name), ['A', 'B']);
      expect((await habits()).map((h) => h.habit.orderIndex), [0, 1]);

      await repo.archiveHabit(a);
      expect((await habits()).map((h) => h.habit.name), ['B']);
    });

    test('geçersiz alışkanlık', () {
      expect(() => repo.addHabit(name: '  ', kind: HabitKind.boolean),
          throwsArgumentError);
      expect(() => repo.addHabit(name: 'Kitap', kind: HabitKind.count),
          throwsArgumentError);
    });
  });

  group('uyku', () {
    test('gün = uyanılan gün, süre ve kalite', () async {
      await repo.logSleep(
        bedTime: at('2026-11-22', 23, 40),
        wakeTime: at(today, 7, 10),
        quality: 4,
      );
      final s = await sleep();
      expect(s.entry!.day, today);
      expect(s.entry!.minutes, 450);
      expect(s.entry!.quality, 4);
      expect(s.goalMinutes, 480);
      expect(s.week.last.done, isFalse);
      expect(s.averageMinutes, 450);
      expect(s.streak.current, 0);
    });

    test('aynı gün tekrar kayıt üzerine yazar', () async {
      await repo.logSleep(
          bedTime: at('2026-11-22', 23, 40), wakeTime: at(today, 7, 10));
      await repo.logSleep(
          bedTime: at('2026-11-22', 23, 40), wakeTime: at(today, 8, 0));

      expect(await db.select(db.sleepLogs).get(), hasLength(1));
      final s = await sleep();
      expect(s.entry!.minutes, 500);
      expect(s.week.last.done, isTrue);
      expect(s.streak.current, 1);
    });

    test('seri ve ortalama', () async {
      for (final d in ['2026-11-21', '2026-11-22', today]) {
        await repo.logSleep(
            bedTime: at(addDays(d, -1), 23, 0), wakeTime: at(d, 7, 0));
      }
      final s = await sleep();
      expect(s.streak.current, 3);
      expect(s.averageMinutes, 480);
      expect(s.week.where((n) => n.entry != null), hasLength(3));
    });

    test('silinen kayıt görünmez', () async {
      final id = await repo.logSleep(
          bedTime: at('2026-11-22', 23, 0), wakeTime: at(today, 7, 0));
      await repo.deleteSleep(id);
      final s = await sleep();
      expect(s.entry, isNull);
      expect(s.averageMinutes, isNull);
    });

    test('geçersiz kayıtlar', () {
      expect(
          () => repo.logSleep(
              bedTime: at(today, 8), wakeTime: at(today, 7)),
          throwsArgumentError);
      expect(
          () => repo.logSleep(
              bedTime: at('2026-11-21', 7), wakeTime: at(today, 7)),
          throwsArgumentError);
      expect(
          () => repo.logSleep(
              bedTime: at('2026-11-22', 23),
              wakeTime: at(today, 7),
              quality: 6),
          throwsArgumentError);
    });
  });

  group('zor gün', () {
    test('aç / kapat, su hedefi yarıya iner', () async {
      expect((await repo.watchEasyDay(today).first).isEasy, isFalse);
      expect(await repo.toggleEasyDay(today), EasyDayToggle.enabled);

      final st = await repo.watchEasyDay(today).first;
      expect(st.isEasy, isTrue);
      expect(st.usedThisMonth, 1);
      expect(st.remaining, 3);
      expect((await water()).goalMl, 1250);
      // Uyku hedefi zor günde düşmez.
      expect((await sleep()).goalMinutes, 480);

      expect(await repo.toggleEasyDay(today), EasyDayToggle.disabled);
      expect((await repo.watchEasyDay(today).first).isEasy, isFalse);
      expect((await water()).goalMl, 2500);
    });

    test('ayda en fazla 4 hak; geçen ayınkiler sayılmaz', () async {
      await markEasy('2026-10-30');
      for (final d in ['2026-11-02', '2026-11-05', '2026-11-09', '2026-11-12']) {
        await markEasy(d);
      }
      final st = await repo.watchEasyDay(today).first;
      expect(st.usedThisMonth, 4);
      expect(st.canEnable, isFalse);
      expect(await repo.toggleEasyDay(today), EasyDayToggle.limitReached);
      expect((await repo.watchEasyDay(today).first).isEasy, isFalse);
    });

    test('ay sınırları', () {
      expect(HabitsRepository.monthOf('2026-11-23'),
          ('2026-11-01', '2026-11-30'));
      expect(HabitsRepository.monthOf('2028-02-10'),
          ('2028-02-01', '2028-02-29'));
      expect(HabitsRepository.monthOf('2026-12-31'),
          ('2026-12-01', '2026-12-31'));
    });
  });
}
