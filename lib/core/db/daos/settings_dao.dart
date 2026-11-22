import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [UserProfile, Goals, EasyDays])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  // ---------- Profil ----------

  Stream<UserProfileRow> watchProfile() =>
      (select(userProfile)..limit(1)).watchSingle();

  Future<void> updateProfile(UserProfileCompanion changes) async {
    final current = await (select(userProfile)..limit(1)).getSingle();
    await (update(userProfile)..where((t) => t.id.equals(current.id)))
        .write(changes.copyWith(updatedAt: Value(nowMs())));
  }

  // ---------- Hedefler ----------

  /// Belirtilen gün için geçerli hedefler: her (tür, gün türü) için
  /// effective_from <= gün olan en yeni satır.
  Stream<List<GoalRow>> watchGoalsFor(String day) {
    final query = select(goals)
      ..where((t) =>
          t.deletedAt.isNull() & t.effectiveFrom.isSmallerOrEqualValue(day))
      ..orderBy([(t) => OrderingTerm.desc(t.effectiveFrom)]);

    return query.watch().map((rows) {
      final latest = <(GoalType, DayType), GoalRow>{};
      for (final row in rows) {
        latest.putIfAbsent((row.type, row.dayType), () => row);
      }
      return latest.values.toList();
    });
  }

  Future<void> setGoal(
    GoalType type,
    double value, {
    DayType dayType = DayType.all,
    String? from,
  }) {
    return into(goals).insert(GoalsCompanion.insert(
      type: type,
      value: value,
      dayType: Value(dayType),
      effectiveFrom: from ?? todayKey(),
    ));
  }
}
