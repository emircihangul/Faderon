import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/utils/units.dart';
import 'package:gym_app/features/workout/data/session_models.dart';
import 'package:gym_app/features/workout/data/workout_repository.dart';
import 'package:gym_app/features/workout/presentation/workout_format.dart';

void main() {
  late AppDatabase db;
  late WorkoutRepository repo;
  late String bench;
  late String plank;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db.workoutDao);
    bench = await repo.addCustomExercise(
      name: 'Bench press',
      muscle: MuscleGroup.chest,
      equipment: Equipment.barbell,
      tracking: ExerciseTracking.weightReps,
    );
    plank = await repo.addCustomExercise(
      name: 'Plank',
      muscle: MuscleGroup.abs,
      equipment: Equipment.none,
      tracking: ExerciseTracking.duration,
    );
  });
  tearDown(() => db.close());

  Future<WorkoutSession?> active() => repo.watchActiveWorkout('tr').first;

  group('antrenman oturumu', () {
    test('başlat → egzersiz ekle → set kaydet', () async {
      expect(await active(), isNull);

      final id = await repo.startWorkout();
      // İkinci kez başlatmak aynı antrenmanı döner.
      expect(await repo.startWorkout(), id);

      final we = await repo.addExercise(id, bench);
      await repo.logSet(we, weightKg: 80, reps: 8);
      await repo.logSet(we, weightKg: 82.5, reps: 6);

      final s = (await active())!;
      expect(s.id, id);
      expect(s.isActive, isTrue);
      expect(s.exercises.single.name, 'Bench press');
      expect(s.exercises.single.sets.map((e) => e.setIndex), [0, 1]);
      expect(s.setCount, 2);
      expect(s.volumeKg, 80 * 8 + 82.5 * 6);
    });

    test('geri al son seti siler, egzersiz çıkarılınca setleri de gider',
        () async {
      final id = await repo.startWorkout();
      final we = await repo.addExercise(id, bench);
      await repo.logSet(we, weightKg: 60, reps: 10);
      final last = await repo.logSet(we, weightKg: 60, reps: 9);

      await repo.deleteSet(last);
      var s = (await active())!;
      expect(s.exercises.single.sets.single.reps, 10);

      // Silinen setin sırası yeniden kullanılmaz ama sıra korunur.
      await repo.logSet(we, weightKg: 60, reps: 8);
      s = (await active())!;
      expect(s.exercises.single.sets.map((e) => e.reps), [10, 8]);

      await repo.removeExercise(we);
      s = (await active())!;
      expect(s.exercises, isEmpty);
      expect(s.setCount, 0);
    });

    test('unutulan antrenman: son setin saatiyle kapanır', () async {
      final id = await repo.startWorkout();
      final we = await repo.addExercise(id, bench);
      await repo.logSet(we, weightKg: 60, reps: 10);

      // Son setten bu yana 6 saat geçmediyse sorulmaz.
      expect(await repo.staleWorkout(), isNull);

      final later = DateTime.now().add(const Duration(hours: 7));
      final stale = (await repo.staleWorkout(now: later))!;
      expect(stale.id, id);
      expect(stale.setCount, 1);
      expect(stale.lastSetAt, isNotNull);

      await repo.closeStaleWorkout(stale);
      expect(await active(), isNull);
      final done = (await repo.watchHistory('tr').first).single;
      expect(done.endedAt!.millisecondsSinceEpoch,
          stale.lastSetAt!.millisecondsSinceEpoch);
    });

    test('unutulan boş antrenman silinir', () async {
      await repo.startWorkout();
      final later = DateTime.now().add(const Duration(hours: 7));
      final stale = (await repo.staleWorkout(now: later))!;
      expect(stale.lastSetAt, isNull);

      await repo.closeStaleWorkout(stale);
      expect(await active(), isNull);
      expect(await repo.watchHistory('tr').first, isEmpty);
    });

    test('bitirince geçmişe düşer, aktif kalmaz', () async {
      final id = await repo.startWorkout();
      final we = await repo.addExercise(id, plank);
      await repo.logSet(we, durationSec: 45);
      await repo.finishWorkout(id);

      expect(await active(), isNull);
      final history = await repo.watchHistory('tr').first;
      expect(history.single.id, id);
      expect(history.single.isActive, isFalse);
      expect(history.single.exercises.single.sets.single.durationSec, 45);

      final detail = await repo.watchWorkout(id, 'tr').first;
      expect(detail!.endedAt, isNotNull);
    });

    test('silinen antrenman ne aktifte ne geçmişte görünür', () async {
      final id = await repo.startWorkout();
      await repo.deleteWorkout(id);
      expect(await active(), isNull);
      expect(await repo.watchHistory('tr').first, isEmpty);
      expect(await repo.watchWorkout(id, 'tr').first, isNull);
    });

    test('akış set eklenince güncellenir', () async {
      final id = await repo.startWorkout();
      final we = await repo.addExercise(id, bench);
      final counts = repo
          .watchActiveWorkout('tr')
          .map((s) => s?.setCount)
          .take(2)
          .toList();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.logSet(we, weightKg: 50, reps: 5);
      expect(await counts, [0, 1]);
    });
  });

  group('geçen sefer + rekor', () {
    test('devam eden antrenman sayılmaz, bitmiş olan sayılır', () async {
      expect((await repo.exerciseHistory(bench)).lastSets, isEmpty);

      final first = await repo.startWorkout();
      final we1 = await repo.addExercise(first, bench);
      await repo.logSet(we1, weightKg: 80, reps: 8);
      await repo.logSet(we1, weightKg: 85, reps: 5);

      // Henüz bitmedi → geçmiş boş.
      var h = await repo.exerciseHistory(bench);
      expect(h.lastSets, isEmpty);
      expect(h.bestWeightKg, isNull);

      await repo.finishWorkout(first);
      h = await repo.exerciseHistory(bench);
      expect(h.lastSets.map((s) => s.weightKg), [80, 85]);
      expect(h.bestWeightKg, 85);
      expect(h.lastDate, isNotNull);

      // İkinci antrenman: geçen sefer hâlâ ilki.
      final second = await repo.startWorkout();
      final we2 = await repo.addExercise(second, bench);
      await repo.logSet(we2, weightKg: 90, reps: 3);
      h = await repo.exerciseHistory(bench);
      expect(h.lastSets.length, 2);
      expect(h.bestWeightKg, 85);

      await repo.finishWorkout(second);
      h = await repo.exerciseHistory(bench);
      expect(h.lastSets.single.weightKg, 90);
      expect(h.bestWeightKg, 90);
    });

    test('silinen setler ve antrenmanlar rekoru etkilemez', () async {
      final id = await repo.startWorkout();
      final we = await repo.addExercise(id, bench);
      await repo.logSet(we, weightKg: 70, reps: 5);
      final heavy = await repo.logSet(we, weightKg: 120, reps: 1);
      await repo.deleteSet(heavy);
      await repo.finishWorkout(id);
      expect((await repo.exerciseHistory(bench)).bestWeightKg, 70);

      await repo.deleteWorkout(id);
      final h = await repo.exerciseHistory(bench);
      expect(h.bestWeightKg, isNull);
      expect(h.lastSets, isEmpty);
    });
  });

  group('biçimlendirme', () {
    SetEntry set({int? reps, double? kg, int? sec, double? m}) => SetEntry(
          id: 'x',
          setIndex: 0,
          reps: reps,
          weightKg: kg,
          durationSec: sec,
          distanceM: m,
          completedAt: DateTime(2026),
        );

    test('saat', () {
      expect(formatClock(const Duration(seconds: 65)), '01:05');
      expect(formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)),
          '1:02:03');
      expect(formatShortClock(45), '0:45');
      expect(formatShortClock(90), '1:30');
    });

    test('kısa set metni', () {
      const m = UnitSystem.metric;
      expect(formatSetShort(set(kg: 82.5, reps: 8), ExerciseTracking.weightReps, m, 'tr'),
          '82,5×8');
      expect(formatSetShort(set(kg: 80, reps: 8), ExerciseTracking.weightReps, m, 'en'),
          '80×8');
      expect(formatSetShort(set(reps: 12), ExerciseTracking.reps, m, 'tr'), '×12');
      expect(formatSetShort(set(sec: 45), ExerciseTracking.duration, m, 'tr'), '0:45');
      expect(
          formatSetShort(set(m: 2500, sec: 750),
              ExerciseTracking.distanceDuration, m, 'tr'),
          '2,5km');
    });

    test('uzun set metni ve lb', () {
      expect(
          formatSetLong(set(kg: 80, reps: 8), ExerciseTracking.weightReps,
              UnitSystem.metric, 'tr', 'tekrar'),
          '80 kg × 8');
      expect(
          formatSetLong(set(reps: 12), ExerciseTracking.reps,
              UnitSystem.metric, 'tr', 'tekrar'),
          '12 tekrar');
      expect(
          formatSetLong(set(m: 2500, sec: 750),
              ExerciseTracking.distanceDuration, UnitSystem.metric, 'tr', ''),
          '2,5 km · 12:30');
      // 100 kg ≈ 220,5 lb
      expect(
          formatSetShort(set(kg: 100, reps: 5), ExerciseTracking.weightReps,
              UnitSystem.imperial, 'en'),
          '220.5×5');
    });
  });
}
