import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/db/enums.dart';
import 'package:faderon/core/services/motivation_picker.dart';
import 'package:faderon/core/services/motivation_stats.dart';
import 'package:faderon/core/utils/dates.dart';

MotivationContent _content(String lang) {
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

LiftSet _set(String ex, String workout, String day, double kg,
        {int reps = 5}) =>
    (
      exerciseId: ex,
      workoutId: workout,
      day: day,
      startedAt: parseDayKey(day).millisecondsSinceEpoch,
      weightKg: kg,
      reps: reps,
    );

void main() {
  final en = _content('en');
  const day = '2026-11-24';

  test('içerik iki dilde yükleniyor', () {
    final tr = _content('tr');
    expect(en.quotes, hasLength(tr.quotes.length));
    expect(tr.template('t_cel_workouts')!.at, [10, 25, 50, 100, 250, 500]);
    expect(tr.template('t_water_streak')!.min, {'n': 3});
    expect(tr.fact('f001')!.year, 2020);
    expect(tr.challenge('c001')!.hardDayOk, isTrue);
  });

  test('aynı gün hep aynı kart, farklı günler farklı', () {
    final a = pickMotivation(day: day, content: en)!;
    final b = pickMotivation(day: day, content: en)!;
    expect(a.contentId, b.contentId);
    expect(a.type, b.type);

    final ids = {
      for (var i = 0; i < 20; i++)
        pickMotivation(day: addDays(day, i), content: en)!.contentId,
    };
    expect(ids.length, greaterThan(10));
    expect(motivationSeed(day), motivationSeed(day));
  });

  test('kutlama her zaman önce gelir, bir kez gösterilir', () {
    const signals = [
      MotivationSignal('t_water_streak', {'n': CountParam(5)}),
      MotivationSignal('t_cel_first_workout'),
    ];
    final pick =
        pickMotivation(day: day, content: en, signals: signals)!;
    expect(pick.type, MotivationCardType.celebration);
    expect(pick.contentId, 't_cel_first_workout');
    expect(pick.milestones, ['t_cel_first_workout']);

    final next = pickMotivation(
        day: day,
        content: en,
        signals: signals,
        achievedMilestones: {'t_cel_first_workout'})!;
    expect(next.type, isNot(MotivationCardType.celebration));
  });

  test('kilometre taşları: ulaşılan en büyüğü, küçükler de işaretlenir', () {
    const s = [MotivationSignal('t_cel_workouts', {'n': CountParam(27)})];
    final pick = pickMotivation(day: day, content: en, signals: s)!;
    expect(pick.params['n'], const CountParam(25));
    expect(pick.milestones, ['t_cel_workouts:10', 't_cel_workouts:25']);

    final again = pickMotivation(
        day: day,
        content: en,
        signals: s,
        achievedMilestones: {'t_cel_workouts:10', 't_cel_workouts:25'})!;
    expect(again.type, isNot(MotivationCardType.celebration));

    // 9 antrenman: henüz taş yok.
    final early = pickMotivation(day: day, content: en, signals: const [
      MotivationSignal('t_cel_workouts', {'n': CountParam(9)}),
    ])!;
    expect(early.type, isNot(MotivationCardType.celebration));
  });

  test('seri kutlaması kendi anahtarıyla', () {
    final pick = pickMotivation(day: day, content: en, signals: const [
      MotivationSignal(
        't_cel_streak',
        {'habit': TextParam('Kitap'), 'n': CountParam(7)},
        't_cel_streak:h1:2026-11-18',
      ),
    ])!;
    expect(pick.contentId, 't_cel_streak');
    expect(pick.milestones, ['t_cel_streak:h1:2026-11-18:7']);
  });

  test('min koşulu sağlanmayan veri kartı çıkmaz', () {
    for (var i = 0; i < 60; i++) {
      final pick = pickMotivation(
        day: addDays(day, i),
        content: en,
        signals: const [
          MotivationSignal('t_water_streak', {'n': CountParam(2)}),
        ],
      )!;
      expect(pick.contentId, isNot('t_water_streak'));
    }
  });

  test('veri kartları da seçiliyor (60 günde en az bir kez)', () {
    var seen = 0;
    for (var i = 0; i < 60; i++) {
      final pick = pickMotivation(
        day: addDays(day, i),
        content: en,
        signals: const [
          MotivationSignal('t_water_streak', {'n': CountParam(4)}),
        ],
      )!;
      if (pick.contentId == 't_water_streak') {
        seen++;
        expect(pick.type, MotivationCardType.data);
        expect(pick.params['n'], const CountParam(4));
      }
    }
    expect(seen, greaterThan(0));
  });

  test('zor günde sadece yumuşak sözler ve zor güne uygun meydan okumalar',
      () {
    for (var i = 0; i < 120; i++) {
      final pick = pickMotivation(
          day: addDays(day, i), content: en, easyDay: true)!;
      expect(suitsEasyDay(pick.type, pick.contentId, en), isTrue,
          reason: pick.toString());
      if (pick.type == MotivationCardType.quote) {
        expect(en.quote(pick.contentId)!.tone, 'gentle');
      }
      if (pick.type == MotivationCardType.challenge) {
        expect(en.challenge(pick.contentId)!.hardDayOk, isTrue);
      }
    }
  });

  test('son 30 günde gösterilen içerik tekrar seçilmez', () {
    final recent = <String>{};
    for (var i = 0; i < 30; i++) {
      final pick = pickMotivation(
          day: addDays(day, i), content: en, recentIds: recent)!;
      expect(recent.contains(pick.contentId), isFalse);
      recent.add(pick.contentId);
    }
  });

  test('şablon değerleri: JSON gidiş-dönüş ve doldurma', () {
    const params = {
      'n': CountParam(3),
      'habit': TextParam('Kitap'),
      'then': WeightParam(60),
      'hours': MinutesParam(440),
      'exercise': ExerciseParam('ex-1'),
    };
    expect(decodeParams(encodeParams(params)), params);
    expect(decodeParams(null), isEmpty);
    expect(decodeParams('{"x":{"t":"?","v":1}}'), isEmpty);
    expect(fillTemplate('{n} gün, {habit}, {unknown}', {'n': '3', 'habit': 'Kitap'}),
        '3 gün, Kitap, {unknown}');
  });

  test('geçmişe bakış: iki dönemde de yapılan ve gelişen egzersiz', () {
    final sets = [
      _set('bench', 'w1', '2026-10-24', 60),
      _set('squat', 'w1', '2026-10-24', 100),
      _set('bench', 'w2', '2026-11-20', 70),
      _set('squat', 'w2', '2026-11-20', 100), // gelişme yok
      _set('row', 'w2', '2026-11-20', 50), // önceden yok
    ];
    final r = liftLookback(sets,
        thenFrom: addDays(day, -31),
        thenTo: addDays(day, -29),
        nowFrom: addDays(day, -14),
        nowTo: day)!;
    expect(r.exerciseId, 'bench');
    expect(r.thenKg, 60);
    expect(r.nowKg, 70);
    expect(volumeBetween(sets, '2026-11-20', day), (70 + 100 + 50) * 5);
  });

  test('yeni rekor: önceki en iyiden ağır, ilk yapılış sayılmaz', () {
    final sets = [
      _set('bench', 'w1', '2026-11-10', 60),
      _set('bench', 'w2', '2026-11-24', 62.5),
      _set('row', 'w2', '2026-11-24', 50),
    ];
    final r = newRecord(sets, since: '2026-11-23')!;
    expect(r.exerciseId, 'bench');
    expect(r.weightKg, 62.5);
    expect(r.workoutId, 'w2');
    expect(newRecord(sets.take(1).toList(), since: '2026-11-01'), isNull);
    expect(newRecord(sets, since: '2026-11-25'), isNull);
  });
}
