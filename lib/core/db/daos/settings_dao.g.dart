// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_dao.dart';

// ignore_for_file: type=lint
mixin _$SettingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UserProfileTable get userProfile => attachedDatabase.userProfile;
  $GoalsTable get goals => attachedDatabase.goals;
  $EasyDaysTable get easyDays => attachedDatabase.easyDays;
  SettingsDaoManager get managers => SettingsDaoManager(this);
}

class SettingsDaoManager {
  final _$SettingsDaoMixin _db;
  SettingsDaoManager(this._db);
  $$UserProfileTableTableManager get userProfile =>
      $$UserProfileTableTableManager(_db.attachedDatabase, _db.userProfile);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db.attachedDatabase, _db.goals);
  $$EasyDaysTableTableManager get easyDays =>
      $$EasyDaysTableTableManager(_db.attachedDatabase, _db.easyDays);
}
