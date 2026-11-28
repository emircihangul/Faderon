/// Ayarlar'daki günlük hedefler (kalori/makro hariç; onlar Beslenme'de).
class DailyGoals {
  const DailyGoals({
    required this.waterMl,
    required this.sleepMinutes,
    this.targetWeightKg,
    this.waterIsDefault = false,
    this.sleepIsDefault = false,
  });

  static const defaultWaterMl = 2500;
  static const defaultSleepMinutes = 480;

  static const defaults = DailyGoals(
    waterMl: defaultWaterMl,
    sleepMinutes: defaultSleepMinutes,
    waterIsDefault: true,
    sleepIsDefault: true,
  );

  final int waterMl;
  final int sleepMinutes;

  /// null → hedef kilo yok.
  final double? targetWeightKg;
  final bool waterIsDefault;
  final bool sleepIsDefault;
}

/// Ayarlar'daki değerlerin geçerli aralıkları (form ve repository ortak).
abstract final class ProfileLimits {
  static const nameMaxLength = 40;
  static const minBirthYear = 1900;

  /// En küçük yaş (doğum yılı üst sınırı = bu yıl − 10).
  static const minAge = 10;
  static const minHeightCm = 100.0;
  static const maxHeightCm = 250.0;
  static const minWeightKg = 30.0;
  static const maxWeightKg = 300.0;

  static const minWaterMl = 500;
  static const maxWaterMl = 6000;
  static const waterStepMl = 250;

  static const minSleepMinutes = 240;
  static const maxSleepMinutes = 720;
  static const sleepStepMinutes = 15;

  /// Zor günde hedeflerin ineceği oranlar.
  static const easyDayScales = [0.25, 0.5, 0.75];
  static const maxEasyDaysPerMonth = 10;

  static int maxBirthYear(DateTime now) => now.year - minAge;
}
