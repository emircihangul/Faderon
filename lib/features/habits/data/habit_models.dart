import '../../../core/db/enums.dart';
import '../../../core/services/streaks.dart';

/// Son 7 günün bir günü: hedef tutturuldu mu, zor gün müydü.
class DayMark {
  const DayMark({required this.day, required this.done, required this.easy});

  final String day;
  final bool done;
  final bool easy;
}

// ---------- Su ----------

class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.loggedAt,
    required this.amountMl,
  });

  final String id;

  /// UTC epoch ms
  final int loggedAt;
  final int amountMl;
}

class WaterStatus {
  const WaterStatus({
    required this.day,
    required this.totalMl,
    required this.goalMl,
    required this.baseGoalMl,
    required this.isEasyDay,
    required this.entries,
    required this.week,
    required this.streak,
  });

  final String day;
  final int totalMl;

  /// O günkü hedef (zor günde küçülmüş hali).
  final int goalMl;

  /// Zor gün uygulanmamış hedef.
  final int baseGoalMl;
  final bool isEasyDay;

  /// O günün kayıtları, eskiden yeniye.
  final List<WaterEntry> entries;

  /// Son 7 gün, eskiden yeniye (son eleman = [day]).
  final List<DayMark> week;
  final StreakResult streak;

  /// 0..1 (hedef aşılırsa 1).
  double get progress =>
      goalMl <= 0 ? 0 : (totalMl / goalMl).clamp(0, 1).toDouble();
  bool get reached => totalMl >= goalMl;
}

// ---------- Alışkanlıklar ----------

class HabitItem {
  const HabitItem({
    required this.id,
    required this.name,
    required this.kind,
    this.target,
    this.unit,
    required this.step,
    this.icon,
    this.color,
    required this.orderIndex,
  });

  final String id;
  final String name;
  final HabitKind kind;

  /// count türünde günlük hedef.
  final double? target;
  final String? unit;
  final double step;
  final String? icon;
  final int? color;
  final int orderIndex;
}

class HabitStatus {
  const HabitStatus({
    required this.habit,
    required this.day,
    required this.value,
    required this.target,
    required this.done,
    required this.week,
    required this.streak,
  });

  final HabitItem habit;
  final String day;

  /// O günkü değer (boolean: 1 / 0).
  final double value;

  /// O günkü hedef (boolean: 1; count: zor günde küçülmüş).
  final double target;
  final bool done;
  final List<DayMark> week;
  final StreakResult streak;
}

// ---------- Uyku ----------

class SleepEntry {
  const SleepEntry({
    required this.id,
    required this.day,
    required this.bedTime,
    required this.wakeTime,
    this.quality,
  });

  final String id;

  /// Uyanılan gün.
  final String day;
  final DateTime bedTime;
  final DateTime wakeTime;

  /// 1–5
  final int? quality;

  int get minutes => wakeTime.difference(bedTime).inMinutes;
}

class SleepNight {
  const SleepNight({
    required this.day,
    this.entry,
    required this.done,
    required this.easy,
  });

  final String day;
  final SleepEntry? entry;
  final bool done;
  final bool easy;
}

class SleepStatus {
  const SleepStatus({
    required this.day,
    this.entry,
    required this.goalMinutes,
    required this.week,
    this.averageMinutes,
    required this.streak,
  });

  final String day;

  /// O gün uyanılan gecenin kaydı (yoksa null).
  final SleepEntry? entry;
  final int goalMinutes;

  /// Son 7 gece, eskiden yeniye.
  final List<SleepNight> week;

  /// Son 7 gecenin kayıtlı olanlarının ortalaması (hiç kayıt yoksa null).
  final int? averageMinutes;
  final StreakResult streak;
}

// ---------- Zor gün ----------

class EasyDayStatus {
  const EasyDayStatus({
    required this.day,
    required this.isEasy,
    required this.usedThisMonth,
    required this.perMonth,
    required this.scale,
  });

  final String day;
  final bool isEasy;

  /// Bu ay işaretlenen zor gün sayısı (bugün dahil).
  final int usedThisMonth;
  final int perMonth;

  /// Hedef çarpanı (0,5 → %50).
  final double scale;

  int get remaining => (perMonth - usedThisMonth).clamp(0, perMonth);

  /// Bugün zor gün yapılabilir mi (zaten zor günse kapatılabilir).
  bool get canEnable => isEasy || usedThisMonth < perMonth;
}

/// Zor gün tuşunun sonucu.
enum EasyDayToggle { enabled, disabled, limitReached }
