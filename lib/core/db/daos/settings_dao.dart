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
      ..orderBy([
        (t) => OrderingTerm.desc(t.effectiveFrom),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);

    return query.watch().map((rows) {
      final latest = <(GoalType, DayType), GoalRow>{};
      for (final row in rows) {
        latest.putIfAbsent((row.type, row.dayType), () => row);
      }
      return latest.values.toList();
    });
  }

  /// Hedefi [from] gününden (varsayılan: bugün) itibaren geçerli yapar.
  /// Aynı gün için zaten satır varsa yeni satır eklenmez, o güncellenir
  /// (gün içinde birkaç kez değiştirmek geçmişi şişirmesin).
  Future<void> setGoal(
    GoalType type,
    double value, {
    DayType dayType = DayType.all,
    String? from,
  }) async {
    final day = from ?? todayKey();
    final existing = await (select(goals)
          ..where((t) =>
              t.deletedAt.isNull() &
              t.type.equalsValue(type) &
              t.dayType.equalsValue(dayType) &
              t.effectiveFrom.equals(day)))
        .get();
    if (existing.isNotEmpty) {
      await (update(goals)
            ..where((t) => t.id.isIn([for (final g in existing) g.id])))
          .write(GoalsCompanion(value: Value(value), updatedAt: Value(nowMs())));
      return;
    }
    await into(goals).insert(GoalsCompanion.insert(
      type: type,
      value: value,
      dayType: Value(dayType),
      effectiveFrom: day,
    ));
  }
}
