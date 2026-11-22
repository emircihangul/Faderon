import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../utils/dates.dart';
import '../utils/units.dart';
import 'daos/settings_dao.dart';
import 'enums.dart';
import 'tables/common.dart';
import 'tables/common_tables.dart';

export 'tables/common_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [UserProfile, Goals, EasyDays],
  daos: [SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  /// Testlerde `AppDatabase(NativeDatabase.memory())` verilebilir.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(name: 'app_db');

  /// Her şema değişikliğinde 1 artır ve migration'a adım ekle.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Tek satırlık profil hep var olsun.
          await into(userProfile).insert(UserProfileCompanion.insert());
        },
        // onUpgrade: (m, from, to) async { ... }  ← 2. haftada ilk kez lazım olacak
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
