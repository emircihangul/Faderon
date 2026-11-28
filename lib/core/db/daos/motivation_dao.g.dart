// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'motivation_dao.dart';

// ignore_for_file: type=lint
mixin _$MotivationDaoMixin on DatabaseAccessor<AppDatabase> {
  $DailyMotivationTable get dailyMotivation => attachedDatabase.dailyMotivation;
  $MilestonesTable get milestones => attachedDatabase.milestones;
  MotivationDaoManager get managers => MotivationDaoManager(this);
}

class MotivationDaoManager {
  final _$MotivationDaoMixin _db;
  MotivationDaoManager(this._db);
  $$DailyMotivationTableTableManager get dailyMotivation =>
      $$DailyMotivationTableTableManager(
        _db.attachedDatabase,
        _db.dailyMotivation,
      );
  $$MilestonesTableTableManager get milestones =>
      $$MilestonesTableTableManager(_db.attachedDatabase, _db.milestones);
}
