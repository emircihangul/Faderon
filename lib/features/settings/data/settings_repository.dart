import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/settings_dao.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';

class SettingsRepository {
  SettingsRepository(this._dao);

  final SettingsDao _dao;

  Stream<UserProfileRow> watchProfile() => _dao.watchProfile();

  /// null → telefonun dili.
  Future<void> setLocale(String? languageCode) =>
      _dao.updateProfile(UserProfileCompanion(locale: Value(languageCode)));

  Future<void> setUnitSystem(UnitSystem system) =>
      _dao.updateProfile(UserProfileCompanion(unitSystem: Value(system)));

  Future<void> setThemePreference(ThemePreference pref) =>
      _dao.updateProfile(UserProfileCompanion(themePreference: Value(pref)));
}
