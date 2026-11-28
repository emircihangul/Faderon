import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/db/tables/common.dart';
import 'package:gym_app/core/services/motivation_picker.dart';
import 'package:gym_app/core/utils/dates.dart';
import 'package:gym_app/features/today/data/motivation_repository.dart';

/// Test için içerik doğrudan dosyalardan.
Future<MotivationContent> fileMotivationLoader(String lang) async {
  String f(String name) =>
      File('assets/motivation/$lang/$name.json').readAsStringSync();
  return MotivationContent.fromJsonStrings(
    lang: lang,
    quotes: f('quotes'),
    challenges: f('challenges'),
    facts: f('facts'),
    templates: f('templates'),
  );
}

void main() {
  const today = '2026-11-24';

  DateTime at(String day, [int hour = 9]) {
    final d = parseDayKey(day);
    return DateTime(d.year, d.month, d.day, hour);
  }

  int ms(String day, [int hour = 9]) =>
      at(day, hour).toUtc().millisecondsSinceEpoch;

  late AppDatabase db;
  late MotivationRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MotivationRepository(db,
        loadContent: fileMotivationLoader, clock: () => at(today));
  });
  tearDown(() => db.close());

  Future<String> workout(String day) async {
    final id = newId();
    await db.into(db.workouts).insert(WorkoutsCompanion.insert(
          id: Value(id),
          startedAt: ms(day),
          endedAt: Value(ms(day, 10)),
          day: day,
        ));
    return id;
  }

  Future<String> exercise(String name) async {
    final id = newId();
    await db.into(db.exercises).insert(ExercisesCompanion.insert(
          id: Value(id),
          customName: Value(name),
          primaryMuscle: MuscleGroup.chest,
          equipment: Equipment.barbell,
          isCustom: const Value(true),
        ));
    return id;
  }

  Future<void> lift(String workoutId, String exerciseId, double kg) async {
    final weId = newId();
    await db.into(db.workoutExercises).insert(WorkoutExercisesCompanion.insert(
          id: Value(weId),
          workoutId: workoutId,
          exerciseId: exerciseId,
          orderIndex: 0,
        ));
    await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
          workoutExerciseId: weId,
          setIndex: 0,
          reps: const Value(5),
          weightKg: Value(kg),
          completedAt: const Value(1),
        ));
  }

  Future<void> markEasy(String day) => db
      .into(db.easyDays)
      .insert(EasyDaysCompanion.insert(day: day, createdAt: 0));

  test('kart seçilir, saklanır, gün içinde ve dil değişince aynı kalır',
      () async {
    final a = await repo.card(today, 'tr');
    expect(a, isNotNull);
    final row = await db.motivationDao.motivationOn(today);
    expect(row!.contentId, a!.contentId);

    final b = await repo.card(today, 'tr');
    final c = await repo.card(today, 'en');
    expect(b!.contentId, a.contentId);
    expect(c!.contentId, a.contentId);
    // Bilinmeyen dil → İngilizce içerik.
    expect((await repo.card(today, 'de'))!.contentId, a.contentId);
  });

  test('ilk antrenman kutlaması bir kez gösterilir', () async {
    await workout(today);
    final card = await repo.card(today, 'tr');
    expect(card!.type, MotivationCardType.celebration);
    expect(card.contentId, 't_cel_first_workout');
    expect(await db.motivationDao.achievedMilestones(),
        contains('t_cel_first_workout'));

    final tomorrow = await repo.card(addDays(today, 1), 'tr');
    expect(tomorrow!.contentId, isNot('t_cel_first_workout'));
  });

  test('yeni rekor kutlaması egzersiz adıyla', () async {
    final bench = await exercise('Bench');
    await lift(await workout(addDays(today, -10)), bench, 60);
    await lift(await workout(today), bench, 62.5);

    final card = await repo.card(today, 'tr');
    expect(card!.contentId, 't_cel_new_pr');
    expect(card.params['value'], const WeightParam(62.5));
    expect(card.exerciseNames[bench], 'Bench');
  });

  test('zor gün açılınca kart yumuşak olanla değişir', () async {
    final en = await fileMotivationLoader('en');
    var found = false;
    for (var i = 0; i < 40 && !found; i++) {
      final d = addDays(today, i);
      final c = await repo.card(d, 'en');
      if (suitsEasyDay(c!.type, c.contentId, en)) continue;
      found = true;
      await markEasy(d);
      final soft = await repo.card(d, 'en');
      expect(suitsEasyDay(soft!.type, soft.contentId, en), isTrue);
      expect(soft.contentId, isNot(c.contentId));
      // Zor gün kapansa da kart artık değişmez.
      await db.habitsDao.deleteEasyDay(d);
      expect((await repo.card(d, 'en'))!.contentId, soft.contentId);
    }
    expect(found, isTrue);
  });

  test('meydan okuma tamamlanır ve geri alınır', () async {
    String? day;
    for (var i = 0; i < 40 && day == null; i++) {
      final d = addDays(today, i);
      final c = await repo.card(d, 'tr');
      if (c!.type == MotivationCardType.challenge) day = d;
    }
    expect(day, isNotNull);
    expect((await repo.card(day!, 'tr'))!.challengeDone, isFalse);
    await repo.toggleChallenge(day);
    expect((await repo.card(day, 'tr'))!.challengeDone, isTrue);
    await repo.toggleChallenge(day);
    expect((await repo.card(day, 'tr'))!.challengeDone, isFalse);
  });

  test('sinyaller: su serisi, haftalık antrenman, ay karşılaştırması',
      () async {
    for (var i = 0; i < 4; i++) {
      final d = addDays(today, -i);
      await db.habitsDao
          .insertWater(day: d, loggedAt: ms(d), amountMl: 2500);
    }
    await workout('2026-10-10');
    await workout('2026-10-20');
    await workout('2026-11-23'); // bu hafta (Pzt)
    await workout(today);

    final signals = await repo.collectSignals(today);
    MotivationSignal? of(String id) {
      for (final s in signals) {
        if (s.templateId == id) return s;
      }
      return null;
    }

    expect(of('t_water_streak')!.params['n'], const CountParam(4));
    expect(of('t_workouts_week')!.params['n'], const CountParam(2));
    expect(of('t_workouts_month')!.params,
        {'then': const CountParam(2), 'now': const CountParam(2)});
    expect(of('t_water_month')!.params['n'], const CountParam(4));
    expect(of('t_first_workout')!.params['days'], const CountParam(45));
    expect(MotivationRepository.weekStart(today), '2026-11-23');
    expect(MotivationRepository.monthStart(today), '2026-11-01');
  });
}
