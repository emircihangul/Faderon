import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/services.dart' show AssetBundle;

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/motivation_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/services/goal_progress.dart';
import '../../../core/services/motivation_picker.dart';
import '../../../core/services/motivation_stats.dart';
import '../../../core/utils/dates.dart';
import '../../habits/data/habits_repository.dart';
import '../../nutrition/data/nutrition_repository.dart';
import 'motivation_models.dart';

/// Bir dilin içeriğini yükler.
typedef MotivationContentLoader = Future<MotivationContent> Function(
    String lang);

/// `assets/motivation/<dil>/*.json` dosyalarından yükleyici.
MotivationContentLoader assetMotivationLoader(AssetBundle bundle) =>
    (lang) async {
      Future<String> file(String name) =>
          bundle.loadString('assets/motivation/$lang/$name.json');
      return MotivationContent.fromJsonStrings(
        lang: lang,
        quotes: await file('quotes'),
        challenges: await file('challenges'),
        facts: await file('facts'),
        templates: await file('templates'),
      );
    };

/// Günün motivasyon kartı: seçer, saklar, seçili dilde gösterir.
class MotivationRepository {
  MotivationRepository(
    this._db, {
    required MotivationContentLoader loadContent,
    DateTime Function()? clock,
  })  : _load = loadContent,
        _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final MotivationContentLoader _load;
  final DateTime Function() _clock;

  MotivationDao get _dao => _db.motivationDao;
  late final HabitsRepository _habits =
      HabitsRepository(_db.habitsDao, clock: _clock);

  /// İçeriği olan diller; diğerlerinde İngilizce.
  static const languages = {'tr', 'en'};
  static const fallbackLanguage = 'en';

  /// Bu kadar gün içinde gösterilen içerik tekrar seçilmez.
  static const recentDays = 30;

  final _content = <String, Future<MotivationContent>>{};
  final _ensuring = <String, Future<void>>{};

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  static String languageFor(String locale) =>
      languages.contains(locale) ? locale : fallbackLanguage;

  Future<MotivationContent> content(String locale) {
    final lang = languageFor(locale);
    return _content.putIfAbsent(lang, () async {
      try {
        return await _load(lang);
      } catch (_) {
        _content.remove(lang); // sonraki denemede yeniden yüklensin
        rethrow;
      }
    });
  }

  /// Günün kartı. Kart yoksa seçilip kaydedilir. Kart, meydan okuma ya da
  /// zor gün değişince yeniden yayınlanır.
  Stream<MotivationCard?> watchCard(String day, String locale) async* {
    final updates = _db.tableUpdates(TableUpdateQuery.onAllTables([
      _db.dailyMotivation,
      _db.easyDays,
    ]));
    yield await card(day, locale);
    await for (final _ in updates) {
      yield await card(day, locale);
    }
  }

  Future<MotivationCard?> card(String day, String locale) async {
    await ensurePick(day);
    final row = await _dao.motivationOn(day);
    if (row == null) return null;
    final c = await content(locale);
    final params = decodeParams(row.params);
    final exerciseIds = {
      for (final p in params.values)
        if (p is ExerciseParam) p.exerciseId,
    };
    final names = exerciseIds.isEmpty
        ? const <String, (ExerciseRow, String)>{}
        : await _db.workoutDao.exercisesByIds(exerciseIds, languageFor(locale));
    final card = MotivationCard(
      day: day,
      type: row.cardType,
      contentId: row.contentId,
      quote: c.quote(row.contentId),
      challenge: c.challenge(row.contentId),
      fact: c.fact(row.contentId),
      template: c.template(row.contentId),
      params: params,
      exerciseNames: {for (final e in names.entries) e.key: e.value.$2},
      challengeCompletedAt: row.challengeCompletedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.challengeCompletedAt!,
              isUtc: true),
    );
    final known = switch (card.type) {
      MotivationCardType.quote => card.quote != null,
      MotivationCardType.challenge => card.challenge != null,
      MotivationCardType.fact => card.fact != null,
      _ => card.template != null,
    };
    return known ? card : null;
  }

  /// O günün kartını seçip kaydeder (zaten varsa dokunmaz). Zor gün sonradan
  /// açıldıysa ve kart zor güne uygun değilse yumuşak bir kartla değiştirir.
  Future<void> ensurePick(String day) {
    final running = _ensuring[day];
    if (running != null) return running;
    // Dikkat: `() => _ensuring.remove(day)` yazılırsa silinen değer (bu
    // future) döner ve whenComplete onu bekler → kendini bekler, kilitlenir.
    final f = _ensure(day).whenComplete(() {
      _ensuring.remove(day);
    });
    _ensuring[day] = f;
    return f;
  }

  Future<void> _ensure(String day) async {
    final existing = await _dao.motivationOn(day);
    final easy = (await _db.habitsDao.easyDaysBetween(day, day)).contains(day);
    if (existing != null) {
      if (!easy) return;
      final c = await content(fallbackLanguage);
      if (suitsEasyDay(existing.cardType, existing.contentId, c)) return;
    }
    // İçerik id'leri ve şablon kuralları iki dilde aynı.
    final c = await content(fallbackLanguage);
    final recent = await _dao.contentIdsBetween(
        addDays(day, -recentDays), addDays(day, -1));
    if (existing != null) recent.add(existing.contentId);
    final pick = pickMotivation(
      day: day,
      content: c,
      signals: await collectSignals(day),
      recentIds: recent,
      achievedMilestones: await _dao.achievedMilestones(),
      easyDay: easy,
    );
    if (pick == null) return;
    await _dao.saveMotivation(
      day: day,
      type: pick.type,
      contentId: pick.contentId,
      params: pick.params.isEmpty ? null : encodeParams(pick.params),
      milestoneKeys: pick.milestones,
      now: _nowMs(),
      replace: existing != null,
    );
  }

  /// Meydan okumayı tamamlandı yapar ya da geri alır.
  Future<void> toggleChallenge(String day) async {
    final row = await _dao.motivationOn(day);
    if (row == null || row.cardType != MotivationCardType.challenge) return;
    await _dao.setChallengeCompleted(
        day, row.challengeCompletedAt == null ? _nowMs() : null);
  }

  // ---------- Sinyaller ----------

  static String weekStart(String day) =>
      addDays(day, -(parseDayKey(day).weekday - DateTime.monday));

  static String monthStart(String day) => '${day.substring(0, 8)}01';

  /// Kullanıcının verisinden şablon adayları. Kutlamalar önce, öncelik
  /// sırasıyla (seçici ilk uygun kutlamayı alır).
  Future<List<MotivationSignal>> collectSignals(String day) async {
    final week = weekStart(day);
    final month = monthStart(day);
    final m = parseDayKey(day);
    final prevMonth = dayKey(DateTime(m.year, m.month - 1, 1));
    final prevMonthEnd = addDays(month, -1);
    final yesterday = addDays(day, -1);

    bool inRange(String d, String from, String to) =>
        d.compareTo(from) >= 0 && d.compareTo(to) <= 0;

    final workouts = [
      for (final w in await _dao.finishedWorkouts())
        if (w.day.compareTo(day) <= 0) w,
    ];
    final total = workouts.length;
    final sets = [
      for (final s in await _dao.liftSets())
        if (s.day.compareTo(day) <= 0) s,
    ];
    final water = await _habits.watchWater(day).first;
    final habits = await _habits.watchHabits(day).first;
    final sleep = await _habits.watchSleep(day).first;

    String streakStart(int current, bool todayDone) =>
        addDays(todayDone ? day : yesterday, -(current - 1));

    final celebrations = <MotivationSignal>[];
    final data = <MotivationSignal>[];

    // ---------- Kutlamalar ----------
    final pr = newRecord(sets, since: yesterday);
    if (pr != null) {
      celebrations.add(MotivationSignal(
        't_cel_new_pr',
        {
          'exercise': ExerciseParam(pr.exerciseId),
          'value': WeightParam(pr.weightKg),
        },
        't_cel_new_pr:${pr.workoutId}:${pr.exerciseId}',
      ));
    }

    final target = goalValueOn(
        await _db.habitsDao.goalHistory(GoalType.targetWeightKg), day);
    final weights = await _dao.weights();
    // 0 → hedef kilo kaldırıldı.
    if (target != null && target > 0 && weights.length >= 2) {
      final first = weights.first.value;
      final last = weights.last.value;
      final reached = first > target
          ? last <= target + 1e-9
          : first < target && last >= target - 1e-9;
      if (reached) {
        celebrations.add(MotivationSignal('t_cel_target_weight', const {},
            't_cel_target_weight:$target'));
      }
    }

    if (total > 0 && workouts.first.day.compareTo(yesterday) >= 0) {
      celebrations.add(const MotivationSignal('t_cel_first_workout'));
    }
    if (total > 0) {
      celebrations.add(MotivationSignal('t_cel_workouts', {'n': CountParam(total)}));
    }

    for (final h in habits) {
      final s = h.streak;
      if (s.current <= 0) continue;
      celebrations.add(MotivationSignal(
        't_cel_streak',
        {'habit': TextParam(h.habit.name), 'n': CountParam(s.current)},
        't_cel_streak:${h.habit.id}:${streakStart(s.current, s.todayDone)}',
      ));
    }
    if (water.streak.current >= 7) {
      celebrations.add(MotivationSignal('t_cel_water_week', const {},
          't_cel_water_week:${streakStart(water.streak.current, water.streak.todayDone)}'));
    }

    final firstMeal = await _dao.firstMealDay();
    if (firstMeal != null && inRange(firstMeal, yesterday, day)) {
      celebrations.add(const MotivationSignal('t_cel_first_meal'));
    }
    final firstBody = await _dao.firstBodyDay();
    if (firstBody != null && inRange(firstBody, yesterday, day)) {
      celebrations.add(const MotivationSignal('t_cel_first_body'));
    }

    final created = await _dao.profileCreatedAt();
    if (created != null) {
      final startDay = dayOfMs(created);
      if (startDay.compareTo(day) <= 0) {
        final appDays = daysBetween(startDay, day).length;
        celebrations
            .add(MotivationSignal('t_cel_app_days', {'n': CountParam(appDays)}));
      }
    }

    // ---------- Senin verinden ----------
    if (water.streak.current > 0) {
      data.add(MotivationSignal(
          't_water_streak', {'n': CountParam(water.streak.current)}));
    }
    if (habits.isNotEmpty) {
      final best = habits.reduce(
          (a, b) => b.streak.current > a.streak.current ? b : a);
      if (best.streak.current > 0) {
        data.add(MotivationSignal('t_habit_streak', {
          'habit': TextParam(best.habit.name),
          'n': CountParam(best.streak.current),
        }));
      }
      // Bu hafta tüm alışkanlıkların tamamlandığı günler.
      var allDone = 0;
      for (final mark in habits.first.week) {
        if (mark.day.compareTo(week) < 0) continue;
        final everyone = habits.every((h) =>
            h.week.any((w) => w.day == mark.day && w.done));
        if (everyone) allDone++;
      }
      data.add(MotivationSignal(
          't_habits_all_week', {'n': CountParam(allDone)}));
    }
    if (sleep.streak.current > 0) {
      data.add(MotivationSignal(
          't_sleep_streak', {'n': CountParam(sleep.streak.current)}));
    }
    final nights = sleep.week.where((n) => n.entry != null).length;
    if (sleep.averageMinutes != null && nights >= 3) {
      data.add(MotivationSignal(
          't_sleep_avg', {'hours': MinutesParam(sleep.averageMinutes!)}));
    }

    final weekCount = workouts.where((w) => inRange(w.day, week, day)).length;
    data.add(MotivationSignal('t_workouts_week', {'n': CountParam(weekCount)}));
    final volume = volumeBetween(sets, week, day);
    if (volume > 0) {
      data.add(MotivationSignal('t_volume_week', {'volume': WeightParam(volume)}));
    }

    final meals = await _dao.mealsBetween(addDays(day, -6), day);
    final mealsWeek = meals.where((e) => inRange(e.day, week, day)).length;
    data.add(MotivationSignal('t_meals_week', {'n': CountParam(mealsWeek)}));
    final protein = <String, double>{};
    for (final e in meals) {
      protein[e.day] = (protein[e.day] ?? 0) + e.proteinG;
    }
    final proteinGoals = await _db.habitsDao.goalHistory(GoalType.proteinG);
    var proteinDays = 0;
    protein.forEach((d, g) {
      final goal = goalValueOn(proteinGoals, d) ??
          NutritionRepository.defaultGoals.protein;
      if (meetsTarget(g, goal)) proteinDays++;
    });
    data.add(MotivationSignal('t_protein_days', {'n': CountParam(proteinDays)}));

    // ---------- Geçmişe bakış ----------
    final lift1m = liftLookback(sets,
        thenFrom: addDays(day, -31),
        thenTo: addDays(day, -29),
        nowFrom: addDays(day, -14),
        nowTo: day);
    if (lift1m != null) {
      data.add(MotivationSignal('t_lift_1m', {
        'exercise': ExerciseParam(lift1m.exerciseId),
        'then': WeightParam(lift1m.thenKg),
        'now': WeightParam(lift1m.nowKg),
      }));
    }
    final lift3m = liftLookback(sets,
        thenTo: addDays(day, -91), nowFrom: addDays(day, -30), nowTo: day);
    if (lift3m != null) {
      data.add(MotivationSignal('t_lift_3m', {
        'exercise': ExerciseParam(lift3m.exerciseId),
        'then': WeightParam(lift3m.thenKg),
        'now': WeightParam(lift3m.nowKg),
      }));
    }
    data.add(MotivationSignal('t_workouts_month', {
      'then': CountParam(
          workouts.where((w) => inRange(w.day, prevMonth, prevMonthEnd)).length),
      'now': CountParam(workouts.where((w) => inRange(w.day, month, day)).length),
    }));
    if (total > 0) {
      data.add(MotivationSignal('t_first_workout', {
        'days': CountParam(daysBetween(workouts.first.day, day).length - 1),
        'n': CountParam(total),
      }));
    }
    data.add(MotivationSignal(
        't_water_month', {'n': CountParam(await _waterDaysBetween(month, day))}));

    return [...celebrations, ...data];
  }

  /// [from]–[to] arasında su hedefinin tutturulduğu gün sayısı.
  Future<int> _waterDaysBetween(String from, String to) async {
    final dao = _db.habitsDao;
    final totals = <String, int>{};
    for (final l in await dao.waterBetween(from, to)) {
      totals[l.day] = (totals[l.day] ?? 0) + l.amountMl;
    }
    if (totals.isEmpty) return 0;
    final goals = await dao.goalHistory(GoalType.waterMl);
    final easy = await dao.easyDaysBetween(from, to);
    final scale = await dao.easyDayScale();
    var n = 0;
    totals.forEach((d, ml) {
      final goal = scaledTarget(
          goalValueOn(goals, d) ?? HabitsRepository.defaultWaterGoalMl,
          easy: easy.contains(d),
          scale: scale);
      if (meetsTarget(ml.toDouble(), goal)) n++;
    });
    return n;
  }
}
