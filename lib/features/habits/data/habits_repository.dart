import '../../../core/db/app_database.dart';
import '../../../core/db/daos/habits_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/services/goal_progress.dart';
import '../../../core/services/streaks.dart';
import '../../../core/utils/dates.dart';
import 'habit_models.dart';

/// Su + alışkanlıklar + uyku. Durum akışları ilgili tablolardan biri
/// değişince (hedef, zor gün dahil) yeniden hesaplanır.
class HabitsRepository {
  HabitsRepository(this._dao, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final HabitsDao _dao;
  final DateTime Function() _clock;

  /// Hedef girilmemişse kullanılan varsayılanlar.
  static const defaultWaterGoalMl = 2500.0;
  static const defaultSleepGoalMinutes = 480.0;

  /// LED şeridindeki gün sayısı.
  static const weekDays = 7;

  /// Seri hesabında geriye en fazla bu kadar gün bakılır.
  static const streakWindowDays = 365;

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  static String _minDay(String a, String b) => a.compareTo(b) <= 0 ? a : b;
  static String _maxDay(String a, String b) => a.compareTo(b) >= 0 ? a : b;

  /// Serinin başladığı gün: [first] (ilk kayıt / ekleme günü), ama en fazla
  /// [streakWindowDays] geriye ve en geç bugün.
  static String _since(String today, String? first) => _maxDay(
        addDays(today, -streakWindowDays),
        _minDay(first ?? today, today),
      );

  // ---------- Su ----------

  Stream<WaterStatus> watchWater(String today) =>
      _dao.watchData(() => _water(today));

  Future<WaterStatus> _water(String today) async {
    final since = _since(today, await _dao.firstWaterDay());
    final weekStart = addDays(today, -(weekDays - 1));
    final from = _minDay(since, weekStart);

    final logs = await _dao.waterBetween(from, today);
    final totals = <String, int>{};
    for (final l in logs) {
      totals[l.day] = (totals[l.day] ?? 0) + l.amountMl;
    }
    final goals = await _dao.goalHistory(GoalType.waterMl);
    final easy = await _dao.easyDaysBetween(from, today);
    final scale = await _dao.easyDayScale();

    double baseGoal(String day) => goalValueOn(goals, day) ?? defaultWaterGoalMl;
    double goal(String day) =>
        scaledTarget(baseGoal(day), easy: easy.contains(day), scale: scale);
    bool ok(String day) =>
        meetsTarget((totals[day] ?? 0).toDouble(), goal(day));

    return WaterStatus(
      day: today,
      totalMl: totals[today] ?? 0,
      goalMl: goal(today).round(),
      baseGoalMl: baseGoal(today).round(),
      isEasyDay: easy.contains(today),
      entries: [
        for (final l in logs)
          if (l.day == today)
            WaterEntry(id: l.id, loggedAt: l.loggedAt, amountMl: l.amountMl),
      ],
      week: [
        for (final d in daysBetween(weekStart, today))
          DayMark(day: d, done: ok(d), easy: easy.contains(d)),
      ],
      streak: computeStreak(
          today: today, since: since, succeeded: ok, easyDays: easy),
    );
  }

  /// Su ekler; gün, [at]'in (varsayılan: şimdi) yerel günüdür.
  Future<String> addWater(int amountMl, {DateTime? at}) {
    if (amountMl <= 0) {
      throw ArgumentError.value(amountMl, 'amountMl', 'pozitif olmalı');
    }
    final when = at ?? _clock();
    return _dao.insertWater(
      day: dayKey(when),
      loggedAt: when.toUtc().millisecondsSinceEpoch,
      amountMl: amountMl,
    );
  }

  /// O günün son su kaydını geri alır. Kayıt yoksa false.
  Future<bool> undoLastWater(String day) async {
    final last = await _dao.lastWaterOn(day);
    if (last == null) return false;
    await _dao.softDeleteWater(last.id);
    return true;
  }

  // ---------- Alışkanlıklar ----------

  Stream<List<HabitStatus>> watchHabits(String today) =>
      _dao.watchData(() => _habits(today));

  Future<List<HabitStatus>> _habits(String today) async {
    final rows = await _dao.activeHabits();
    if (rows.isEmpty) return const [];

    final windowStart = addDays(today, -streakWindowDays);
    final logs = await _dao.habitLogsBetween(windowStart, today);
    final values = <String, Map<String, double>>{};
    for (final l in logs) {
      values.putIfAbsent(l.habitId, () => {})[l.day] = l.value;
    }
    final easy = await _dao.easyDaysBetween(windowStart, today);
    final scale = await _dao.easyDayScale();
    final weekStart = addDays(today, -(weekDays - 1));

    return [
      for (final h in rows)
        _habitStatus(h, today, weekStart, values[h.id] ?? const {}, easy,
            scale),
    ];
  }

  HabitStatus _habitStatus(
    HabitRow h,
    String today,
    String weekStart,
    Map<String, double> values,
    Set<String> easy,
    double scale,
  ) {
    double target(String day) => h.kind == HabitKind.count
        ? countTarget(h.targetValue ?? 1, easy: easy.contains(day), scale: scale)
        : 1;
    bool ok(String day) => meetsTarget(values[day] ?? 0, target(day));

    return HabitStatus(
      habit: _item(h),
      day: today,
      value: values[today] ?? 0,
      target: target(today),
      done: ok(today),
      week: [
        for (final d in daysBetween(weekStart, today))
          DayMark(day: d, done: ok(d), easy: easy.contains(d)),
      ],
      streak: computeStreak(
        today: today,
        since: _since(today, dayOfMs(h.createdAt)),
        succeeded: ok,
        easyDays: easy,
      ),
    );
  }

  /// Sayısal hedef zor günde küçülür ve yukarı yuvarlanır (20 → 10, 5 → 3).
  static double countTarget(double target,
          {required bool easy, required double scale}) =>
      easy ? (target * scale).ceilToDouble() : target;

  Future<String> addHabit({
    required String name,
    required HabitKind kind,
    double? target,
    String? unit,
    double step = 1,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'boş olamaz');
    }
    final isCount = kind == HabitKind.count;
    if (isCount && (target == null || target <= 0)) {
      throw ArgumentError.value(target, 'target', 'sayısal alışkanlıkta pozitif olmalı');
    }
    if (step <= 0) {
      throw ArgumentError.value(step, 'step', 'pozitif olmalı');
    }
    final trimmedUnit = unit?.trim();
    return _dao.insertHabit(
      name: trimmed,
      kind: kind,
      target: isCount ? target : null,
      unit: isCount && trimmedUnit != null && trimmedUnit.isNotEmpty
          ? trimmedUnit
          : null,
      step: step,
      createdAt: _nowMs(),
    );
  }

  /// Arşivlenen alışkanlık listeden kalkar; kayıtları silinmez.
  Future<void> archiveHabit(String id) => _dao.archiveHabit(id);

  Future<void> setHabitValue(String habitId, String day, double value) =>
      _dao.upsertHabitLog(habitId, day, value < 0 ? 0 : value);

  /// Evet/hayır alışkanlığı: yapıldı ↔ yapılmadı.
  Future<void> toggleHabit(String habitId, String day) async {
    final current = (await _dao.habitLog(habitId, day))?.value ?? 0;
    await setHabitValue(habitId, day, current >= 1 ? 0 : 1);
  }

  /// Sayısal alışkanlık: adım kadar artır / azalt (0'ın altına inmez).
  Future<void> stepHabit(String habitId, String day, {required bool up}) async {
    final habit = await _dao.habitById(habitId);
    if (habit == null) return;
    final current = (await _dao.habitLog(habitId, day))?.value ?? 0;
    await setHabitValue(
        habitId, day, up ? current + habit.step : current - habit.step);
  }

  static HabitItem _item(HabitRow h) => HabitItem(
        id: h.id,
        name: h.name,
        kind: h.kind,
        target: h.targetValue,
        unit: h.unit,
        step: h.step,
        icon: h.icon,
        color: h.color,
        orderIndex: h.orderIndex,
      );

  // ---------- Zor gün ----------

  /// Ayın ilk ve son günü: '2026-11-23' → ('2026-11-01', '2026-11-30').
  static (String, String) monthOf(String day) {
    final d = parseDayKey(day);
    return (
      dayKey(DateTime(d.year, d.month, 1)),
      dayKey(DateTime(d.year, d.month + 1, 0)),
    );
  }

  Stream<EasyDayStatus> watchEasyDay(String day) =>
      _dao.watchData(() => _easyDay(day));

  Future<EasyDayStatus> _easyDay(String day) async {
    final (first, last) = monthOf(day);
    final used = await _dao.easyDaysBetween(first, last);
    return EasyDayStatus(
      day: day,
      isEasy: used.contains(day),
      usedThisMonth: used.length,
      perMonth: await _dao.easyDaysPerMonth(),
      scale: await _dao.easyDayScale(),
    );
  }

  /// O günü zor gün yapar ya da geri alır. Ayın hakkı dolduysa açmaz.
  Future<EasyDayToggle> toggleEasyDay(String day) async {
    final status = await _easyDay(day);
    if (status.isEasy) {
      await _dao.deleteEasyDay(day);
      return EasyDayToggle.disabled;
    }
    if (!status.canEnable) return EasyDayToggle.limitReached;
    await _dao.insertEasyDay(day, createdAt: _nowMs());
    return EasyDayToggle.enabled;
  }

  // ---------- Uyku ----------

  Stream<SleepStatus> watchSleep(String today) =>
      _dao.watchData(() => _sleep(today));

  Future<SleepStatus> _sleep(String today) async {
    final since = _since(today, await _dao.firstSleepDay());
    final weekStart = addDays(today, -(weekDays - 1));
    final from = _minDay(since, weekStart);

    final byDay = <String, SleepEntry>{};
    for (final l in await _dao.sleepBetween(from, today)) {
      byDay[l.day] = _sleepEntry(l); // createdAt sırasıyla: en yenisi kalır
    }
    final goals = await _dao.goalHistory(GoalType.sleepMinutes);
    final easy = await _dao.easyDaysBetween(from, today);
    final scale = await _dao.easyDayScale();

    double goal(String day) => scaledTarget(
        goalValueOn(goals, day) ?? defaultSleepGoalMinutes,
        easy: easy.contains(day),
        scale: scale);
    bool ok(String day) {
      final e = byDay[day];
      return e != null && meetsTarget(e.minutes.toDouble(), goal(day));
    }

    final week = [
      for (final d in daysBetween(weekStart, today))
        SleepNight(
            day: d, entry: byDay[d], done: ok(d), easy: easy.contains(d)),
    ];
    final logged = [
      for (final n in week)
        if (n.entry != null) n.entry!.minutes,
    ];

    return SleepStatus(
      day: today,
      entry: byDay[today],
      goalMinutes: goal(today).round(),
      week: week,
      averageMinutes: logged.isEmpty
          ? null
          : (logged.reduce((a, b) => a + b) / logged.length).round(),
      streak: computeStreak(
          today: today, since: since, succeeded: ok, easyDays: easy),
    );
  }

  /// Uyku kaydı; gün = uyanılan gün. O gün için kayıt varsa üzerine yazar.
  Future<String> logSleep({
    required DateTime bedTime,
    required DateTime wakeTime,
    int? quality,
  }) {
    if (!wakeTime.isAfter(bedTime)) {
      throw ArgumentError('Kalkış saati yatıştan sonra olmalı');
    }
    if (wakeTime.difference(bedTime) > const Duration(hours: 24)) {
      throw ArgumentError('Uyku 24 saatten uzun olamaz');
    }
    if (quality != null && (quality < 1 || quality > 5)) {
      throw ArgumentError.value(quality, 'quality', '1–5 arası olmalı');
    }
    return _dao.upsertSleep(
      day: dayKey(wakeTime),
      bedTime: bedTime.toUtc().millisecondsSinceEpoch,
      wakeTime: wakeTime.toUtc().millisecondsSinceEpoch,
      quality: quality,
    );
  }

  Future<void> deleteSleep(String id) => _dao.softDeleteSleep(id);

  static SleepEntry _sleepEntry(SleepLogRow r) => SleepEntry(
        id: r.id,
        day: r.day,
        bedTime: DateTime.fromMillisecondsSinceEpoch(r.bedTime, isUtc: true)
            .toLocal(),
        wakeTime: DateTime.fromMillisecondsSinceEpoch(r.wakeTime, isUtc: true)
            .toLocal(),
        quality: r.quality,
      );
}
