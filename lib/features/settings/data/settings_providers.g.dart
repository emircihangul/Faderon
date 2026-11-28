// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'c40027d9b44d2ebda8ebb682c0b2a3d6f4e1ec51';

/// Profil satırı; DB değişince otomatik güncellenir.

@ProviderFor(profile)
final profileProvider = ProfileProvider._();

/// Profil satırı; DB değişince otomatik güncellenir.

final class ProfileProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserProfileRow>,
          UserProfileRow,
          Stream<UserProfileRow>
        >
    with $FutureModifier<UserProfileRow>, $StreamProvider<UserProfileRow> {
  /// Profil satırı; DB değişince otomatik güncellenir.
  ProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileHash();

  @$internal
  @override
  $StreamProviderElement<UserProfileRow> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<UserProfileRow> create(Ref ref) {
    return profile(ref);
  }
}

String _$profileHash() => r'04457e35243023187cb62ec7cc1bfe583c40ba0b';

/// Bugün geçerli su / uyku / hedef kilo hedefleri (Profil ve hedefler).

@ProviderFor(dailyGoals)
final dailyGoalsProvider = DailyGoalsProvider._();

/// Bugün geçerli su / uyku / hedef kilo hedefleri (Profil ve hedefler).

final class DailyGoalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyGoals>,
          DailyGoals,
          Stream<DailyGoals>
        >
    with $FutureModifier<DailyGoals>, $StreamProvider<DailyGoals> {
  /// Bugün geçerli su / uyku / hedef kilo hedefleri (Profil ve hedefler).
  DailyGoalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyGoalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyGoalsHash();

  @$internal
  @override
  $StreamProviderElement<DailyGoals> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DailyGoals> create(Ref ref) {
    return dailyGoals(ref);
  }
}

String _$dailyGoalsHash() => r'5c3d09f38cba3364a585cb6272c010421d9472f1';

/// Seçili dil. null → telefonun dili.

@ProviderFor(appLocale)
final appLocaleProvider = AppLocaleProvider._();

/// Seçili dil. null → telefonun dili.

final class AppLocaleProvider
    extends $FunctionalProvider<Locale?, Locale?, Locale?>
    with $Provider<Locale?> {
  /// Seçili dil. null → telefonun dili.
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  $ProviderElement<Locale?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Locale? create(Ref ref) {
    return appLocale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale?>(value),
    );
  }
}

String _$appLocaleHash() => r'86c0013884ed299942e2cb406b55fc9539e69520';

@ProviderFor(unitSystem)
final unitSystemProvider = UnitSystemProvider._();

final class UnitSystemProvider
    extends $FunctionalProvider<UnitSystem, UnitSystem, UnitSystem>
    with $Provider<UnitSystem> {
  UnitSystemProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unitSystemProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unitSystemHash();

  @$internal
  @override
  $ProviderElement<UnitSystem> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UnitSystem create(Ref ref) {
    return unitSystem(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UnitSystem value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UnitSystem>(value),
    );
  }
}

String _$unitSystemHash() => r'8f01ca6eafe34b4d91657118d17833ab12982863';

/// Seçili tema. Profil yüklenene kadar telefonun ayarı.

@ProviderFor(appThemeMode)
final appThemeModeProvider = AppThemeModeProvider._();

/// Seçili tema. Profil yüklenene kadar telefonun ayarı.

final class AppThemeModeProvider
    extends $FunctionalProvider<ThemeMode, ThemeMode, ThemeMode>
    with $Provider<ThemeMode> {
  /// Seçili tema. Profil yüklenene kadar telefonun ayarı.
  AppThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeModeHash();

  @$internal
  @override
  $ProviderElement<ThemeMode> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeMode create(Ref ref) {
    return appThemeMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$appThemeModeHash() => r'9734cd6a641602bdda91591c9f73d7aedde97a17';
