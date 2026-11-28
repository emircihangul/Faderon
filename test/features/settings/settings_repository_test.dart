import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/utils/dates.dart';
import 'package:gym_app/core/utils/units.dart';
import 'package:gym_app/features/settings/data/settings_models.dart';
import 'package:gym_app/features/settings/data/settings_repository.dart';
import 'package:gym_app/features/settings/presentation/profile_form.dart';

void main() {
  const today = '2026-11-28';
  var now = DateTime(2026, 11, 28, 9);

  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    now = DateTime(2026, 11, 28, 9);
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db.settingsDao, clock: () => now);
  });
  tearDown(() => db.close());

  Future<UserProfileRow> profile() => repo.watchProfile().first;
  Future<DailyGoals> goals() => repo.watchDailyGoals().first;
  Future<List<GoalRow>> goalRows(GoalType type) =>
      (db.select(db.goals)..where((t) => t.type.equalsValue(type))).get();

  group('profil', () {
    test('yeni profilde karşılama tamamlanmamış', () async {
      final p = await profile();
      expect(p.onboardingDone, isFalse);
      await repo.completeOnboarding();
      expect((await profile()).onboardingDoneAt,
          now.toUtc().millisecondsSinceEpoch);
    });

    test('kaydet, boş alan silinir', () async {
      await repo.saveProfile(
          displayName: '  Emir  ', birthYear: 2004, heightCm: 180.04);
      var p = await profile();
      expect(p.displayName, 'Emir');
      expect(p.birthYear, 2004);
      expect(p.heightCm, 180.0);

      await repo.saveProfile(displayName: '');
      p = await profile();
      expect(p.displayName, isNull);
      expect(p.birthYear, isNull);
      expect(p.heightCm, isNull);
    });

    test('aralık dışı değerler reddedilir', () async {
      expect(() => repo.saveProfile(birthYear: 1899), throwsArgumentError);
      expect(() => repo.saveProfile(birthYear: 2017), throwsArgumentError);
      expect(() => repo.saveProfile(heightCm: 99), throwsArgumentError);
      expect(() => repo.saveProfile(heightCm: 251), throwsArgumentError);
      expect(() => repo.saveProfile(displayName: 'x' * 41),
          throwsArgumentError);
      await repo.saveProfile(birthYear: 2016); // tam 10 yaş: geçerli
    });

    test('zor gün ayarları', () async {
      await repo.setEasyDaySettings(scale: 0.75, perMonth: 0);
      final p = await profile();
      expect(p.easyDayScale, 0.75);
      expect(p.easyDaysPerMonth, 0);
      expect(() => repo.setEasyDaySettings(scale: 0.6, perMonth: 4),
          throwsArgumentError);
      expect(() => repo.setEasyDaySettings(scale: 0.5, perMonth: 11),
          throwsArgumentError);
    });
  });

  group('günlük hedefler', () {
    test('varsayılanlar; değişmeyen hedef yazılmaz', () async {
      var g = await goals();
      expect(g.waterMl, 2500);
      expect(g.sleepMinutes, 480);
      expect(g.targetWeightKg, isNull);
      expect(g.waterIsDefault, isTrue);

      await repo.setDailyGoals(waterMl: 2500, sleepMinutes: 480);
      expect(await db.select(db.goals).get(), isEmpty);

      await repo.setDailyGoals(
          waterMl: 3000, sleepMinutes: 480, targetWeightKg: 75.123);
      g = await goals();
      expect(g.waterMl, 3000);
      expect(g.waterIsDefault, isFalse);
      expect(g.sleepIsDefault, isTrue);
      expect(g.targetWeightKg, 75.12);
      expect(await goalRows(GoalType.sleepMinutes), isEmpty);
    });

    test('aynı gün tekrar değiştirince yeni satır eklenmez', () async {
      await repo.setDailyGoals(waterMl: 3000, sleepMinutes: 450);
      await repo.setDailyGoals(waterMl: 2750, sleepMinutes: 450);
      final rows = await goalRows(GoalType.waterMl);
      expect(rows, hasLength(1));
      expect(rows.single.value, 2750);
      expect(rows.single.effectiveFrom, today);
      expect((await goals()).waterMl, 2750);
    });

    test('ertesi gün yeni satır; geçmiş gün eski hedefle kalır', () async {
      await repo.setDailyGoals(waterMl: 3000, sleepMinutes: 480);
      now = DateTime(2026, 11, 29, 9);
      await repo.setDailyGoals(waterMl: 2000, sleepMinutes: 480);
      final history = await db.habitsDao.goalHistory(GoalType.waterMl);
      expect(history, [(today, 3000.0), ('2026-11-29', 2000.0)]);
      final yesterday = await db.settingsDao.watchGoalsFor(today).first;
      expect(SettingsRepository.dailyGoalsFrom(yesterday).waterMl, 3000);
    });

    test('hedef kilo kaldırılınca 0 yazılır, null okunur', () async {
      await repo.setDailyGoals(
          waterMl: 2500, sleepMinutes: 480, targetWeightKg: 75);
      now = DateTime(2026, 11, 29, 9);
      await repo.setDailyGoals(waterMl: 2500, sleepMinutes: 480);
      expect((await goals()).targetWeightKg, isNull);
      final history = await db.habitsDao.goalHistory(GoalType.targetWeightKg);
      expect(history.last, ('2026-11-29', 0.0));
    });

    test('aralık dışı hedefler reddedilir', () async {
      await expectLater(repo.setDailyGoals(waterMl: 400, sleepMinutes: 480),
          throwsArgumentError);
      await expectLater(repo.setDailyGoals(waterMl: 2500, sleepMinutes: 800),
          throwsArgumentError);
      await expectLater(
          repo.setDailyGoals(
              waterMl: 2500, sleepMinutes: 480, targetWeightKg: 20),
          throwsArgumentError);
      expect(await db.select(db.goals).get(), isEmpty);
    });
  });

  group('ProfileDraft.parse', () {
    final at = DateTime(2026, 11, 28);

    test('metrik: virgüllü sayılar, boşlar null', () {
      final p = ProfileDraft(
        name: ' Emir ',
        birthYear: '2004',
        height: '180,5',
        currentWeight: '80,5',
        targetWeight: '',
        waterMl: 9000,
      ).parse(UnitSystem.metric, now: at);
      expect(p.displayName, 'Emir');
      expect(p.birthYear, 2004);
      expect(p.heightCm, 180.5);
      expect(p.currentWeightKg, 80.5);
      expect(p.targetWeightKg, isNull);
      expect(p.waterMl, 6000); // sınıra çekilir
    });

    test('imperial: lb ve inç metriğe çevrilir', () {
      final p = ProfileDraft(height: '70', targetWeight: '165')
          .parse(UnitSystem.imperial, now: at);
      expect(p.heightCm, closeTo(177.8, 0.05));
      expect(p.targetWeightKg, closeTo(74.84, 0.01));
    });

    test('imperial: dokunulmayan alan kayıtlı değeri korur', () async {
      await repo.saveProfile(heightCm: 180);
      await repo.setDailyGoals(
          waterMl: 2500, sleepMinutes: 480, targetWeightKg: 75);
      final d = ProfileDraft.from(
          await profile(), await goals(), UnitSystem.imperial, 'tr');
      expect(d.targetWeight, '165,3');
      expect(d.height, '70,9');
      var p = d.parse(UnitSystem.imperial, now: at);
      expect(p.targetWeightKg, 75);
      expect(p.heightCm, 180);
      d.targetWeight = '160';
      p = d.parse(UnitSystem.imperial, now: at);
      expect(p.targetWeightKg, closeTo(72.57, 0.01));
    });

    test('hatalı değerler FormatException', () {
      for (final d in [
        ProfileDraft(birthYear: '1850'),
        ProfileDraft(birthYear: '20x4'),
        ProfileDraft(height: '50'),
        ProfileDraft(height: 'abc'),
        ProfileDraft(currentWeight: '500'),
        ProfileDraft(targetWeight: '10'),
      ]) {
        expect(() => d.parse(UnitSystem.metric, now: at),
            throwsFormatException);
      }
    });

    test('hatalı alan işaretlenir, düzelince temizlenir', () {
      final cases = {
        ProfileField.birthYear: ProfileDraft(birthYear: '1850'),
        ProfileField.height: ProfileDraft(height: 'abc'),
        ProfileField.currentWeight: ProfileDraft(currentWeight: '500'),
        ProfileField.targetWeight: ProfileDraft(targetWeight: '10'),
      };
      cases.forEach((field, d) {
        expect(() => d.parse(UnitSystem.metric, now: at),
            throwsA(isA<ProfileFieldError>()
                .having((e) => e.field, 'field', field)));
        expect(d.invalid.value, field);
      });
      final d = cases[ProfileField.height]!..height = '180';
      d.parse(UnitSystem.metric, now: at);
      expect(d.invalid.value, isNull);
    });
  });

  test('dayKey ile bugün aynı', () => expect(dayKey(now), today));
}
