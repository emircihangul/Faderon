import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/database_provider.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import 'settings_models.dart';
import 'settings_repository.dart';

part 'settings_providers.g.dart';

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepository(ref.watch(appDatabaseProvider).settingsDao);

/// Profil satırı; DB değişince otomatik güncellenir.
@Riverpod(keepAlive: true)
Stream<UserProfileRow> profile(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watchProfile();

/// Bugün geçerli su / uyku / hedef kilo hedefleri (Profil ve hedefler).
@riverpod
Stream<DailyGoals> dailyGoals(Ref ref) =>
    ref.watch(settingsRepositoryProvider).watchDailyGoals();

/// Seçili dil. null → telefonun dili.
@riverpod
Locale? appLocale(Ref ref) {
  final code = ref.watch(profileProvider).value?.locale;
  return code == null ? null : Locale(code);
}

@riverpod
UnitSystem unitSystem(Ref ref) =>
    ref.watch(profileProvider).value?.unitSystem ?? UnitSystem.metric;

/// Seçili tema. Profil yüklenene kadar telefonun ayarı.
@riverpod
ThemeMode appThemeMode(Ref ref) =>
    switch (ref.watch(profileProvider).value?.themePreference) {
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
      ThemePreference.system || null => ThemeMode.system,
    };
