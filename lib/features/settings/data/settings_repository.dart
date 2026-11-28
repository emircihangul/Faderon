import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/settings_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/units.dart';
import 'settings_models.dart';

class SettingsRepository {
  SettingsRepository(this._dao, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final SettingsDao _dao;
  final DateTime Function() _clock;

  Stream<UserProfileRow> watchProfile() => _dao.watchProfile();

  /// null → telefonun dili.
  Future<void> setLocale(String? languageCode) =>
      _dao.updateProfile(UserProfileCompanion(locale: Value(languageCode)));

  Future<void> setUnitSystem(UnitSystem system) =>
      _dao.updateProfile(UserProfileCompanion(unitSystem: Value(system)));

  Future<void> setThemePreference(ThemePreference pref) =>
      _dao.updateProfile(UserProfileCompanion(themePreference: Value(pref)));

  // ---------- Profil ----------

  /// Ad, doğum yılı ve boyu kaydeder. Boş bırakılan alan silinir (null).
  /// Aralık dışı değerde [ArgumentError] (bkz. [ProfileLimits]).
  Future<void> saveProfile({
    String? displayName,
    int? birthYear,
    double? heightCm,
  }) {
    final name = displayName?.trim();
    if (name != null && name.length > ProfileLimits.nameMaxLength) {
      throw ArgumentError.value(name, 'displayName');
    }
    if (birthYear != null &&
        (birthYear < ProfileLimits.minBirthYear ||
            birthYear > ProfileLimits.maxBirthYear(_clock()))) {
      throw ArgumentError.value(birthYear, 'birthYear');
    }
    if (heightCm != null &&
        (!heightCm.isFinite ||
            heightCm < ProfileLimits.minHeightCm ||
            heightCm > ProfileLimits.maxHeightCm)) {
      throw ArgumentError.value(heightCm, 'heightCm');
    }
    return _dao.updateProfile(UserProfileCompanion(
      displayName: Value(name == null || name.isEmpty ? null : name),
      birthYear: Value(birthYear),
      heightCm: Value(
          heightCm == null ? null : double.parse(heightCm.toStringAsFixed(1))),
    ));
  }

  /// Zor gün ayarları: hedefin ineceği oran ve aylık hak.
  Future<void> setEasyDaySettings({
    required double scale,
    required int perMonth,
  }) {
    if (!ProfileLimits.easyDayScales.any((s) => (s - scale).abs() < 1e-9)) {
      throw ArgumentError.value(scale, 'scale');
    }
    if (perMonth < 0 || perMonth > ProfileLimits.maxEasyDaysPerMonth) {
      throw ArgumentError.value(perMonth, 'perMonth');
    }
    return _dao.updateProfile(UserProfileCompanion(
      easyDayScale: Value(scale),
      easyDaysPerMonth: Value(perMonth),
    ));
  }

  /// İlk açılış ekranı bitti (ya da atlandı); bir daha gösterilmez.
  Future<void> completeOnboarding() => _dao.updateProfile(UserProfileCompanion(
      onboardingDoneAt: Value(_clock().toUtc().millisecondsSinceEpoch)));

  // ---------- Günlük hedefler ----------

  /// Bugün geçerli su / uyku / hedef kilo. Girilmemişse varsayılanlar.
  Stream<DailyGoals> watchDailyGoals() =>
      _dao.watchGoalsFor(dayKey(_clock())).map(dailyGoalsFrom);

  static DailyGoals dailyGoalsFrom(List<GoalRow> rows) {
    double? water, sleep, weight;
    for (final g in rows) {
      if (g.dayType != DayType.all) continue;
      switch (g.type) {
        case GoalType.waterMl:
          water = g.value;
        case GoalType.sleepMinutes:
          sleep = g.value;
        case GoalType.targetWeightKg:
          weight = g.value;
        default:
          break;
      }
    }
    return DailyGoals(
      waterMl: water?.round() ?? DailyGoals.defaultWaterMl,
      sleepMinutes: sleep?.round() ?? DailyGoals.defaultSleepMinutes,
      // 0 → hedef kilo kaldırıldı.
      targetWeightKg: weight != null && weight > 0 ? weight : null,
      waterIsDefault: water == null,
      sleepIsDefault: sleep == null,
    );
  }

  /// Bugünden itibaren geçerli hedefleri kaydeder. Sadece değişen hedef
  /// yazılır (geçmiş günler eski hedefle değerlendirilmeye devam eder).
  /// [targetWeightKg] null → hedef kilo kaldırılır.
  Future<void> setDailyGoals({
    required int waterMl,
    required int sleepMinutes,
    double? targetWeightKg,
  }) async {
    if (waterMl < ProfileLimits.minWaterMl ||
        waterMl > ProfileLimits.maxWaterMl) {
      throw ArgumentError.value(waterMl, 'waterMl');
    }
    if (sleepMinutes < ProfileLimits.minSleepMinutes ||
        sleepMinutes > ProfileLimits.maxSleepMinutes) {
      throw ArgumentError.value(sleepMinutes, 'sleepMinutes');
    }
    if (targetWeightKg != null &&
        (!targetWeightKg.isFinite ||
            targetWeightKg < ProfileLimits.minWeightKg ||
            targetWeightKg > ProfileLimits.maxWeightKg)) {
      throw ArgumentError.value(targetWeightKg, 'targetWeightKg');
    }

    final day = dayKey(_clock());
    final current = dailyGoalsFrom(await _dao.watchGoalsFor(day).first);
    final weight = targetWeightKg == null
        ? null
        : double.parse(targetWeightKg.toStringAsFixed(2));

    await _dao.transaction(() async {
      if (waterMl != current.waterMl) {
        await _dao.setGoal(GoalType.waterMl, waterMl.toDouble(), from: day);
      }
      if (sleepMinutes != current.sleepMinutes) {
        await _dao.setGoal(GoalType.sleepMinutes, sleepMinutes.toDouble(),
            from: day);
      }
      if ((weight ?? 0) != (current.targetWeightKg ?? 0)) {
        await _dao.setGoal(GoalType.targetWeightKg, weight ?? 0, from: day);
      }
    });
  }
}
