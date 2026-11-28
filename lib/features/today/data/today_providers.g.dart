// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(motivationRepository)
final motivationRepositoryProvider = MotivationRepositoryProvider._();

final class MotivationRepositoryProvider
    extends
        $FunctionalProvider<
          MotivationRepository,
          MotivationRepository,
          MotivationRepository
        >
    with $Provider<MotivationRepository> {
  MotivationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'motivationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$motivationRepositoryHash();

  @$internal
  @override
  $ProviderElement<MotivationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MotivationRepository create(Ref ref) {
    return motivationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MotivationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MotivationRepository>(value),
    );
  }
}

String _$motivationRepositoryHash() =>
    r'93f375980281acb0875fa2d92a8ab082bc636ca6';

/// Günün kartı. [day]: 'YYYY-MM-DD'; [locale]: 'tr' / 'en'.

@ProviderFor(todayMotivation)
final todayMotivationProvider = TodayMotivationFamily._();

/// Günün kartı. [day]: 'YYYY-MM-DD'; [locale]: 'tr' / 'en'.

final class TodayMotivationProvider
    extends
        $FunctionalProvider<
          AsyncValue<MotivationCard?>,
          MotivationCard?,
          Stream<MotivationCard?>
        >
    with $FutureModifier<MotivationCard?>, $StreamProvider<MotivationCard?> {
  /// Günün kartı. [day]: 'YYYY-MM-DD'; [locale]: 'tr' / 'en'.
  TodayMotivationProvider._({
    required TodayMotivationFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'todayMotivationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$todayMotivationHash();

  @override
  String toString() {
    return r'todayMotivationProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<MotivationCard?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<MotivationCard?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return todayMotivation(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is TodayMotivationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$todayMotivationHash() => r'0ba7b64ecc5ac9efa1237bc3889212e9a9b4e7ab';

/// Günün kartı. [day]: 'YYYY-MM-DD'; [locale]: 'tr' / 'en'.

final class TodayMotivationFamily extends $Family
    with $FunctionalFamilyOverride<Stream<MotivationCard?>, (String, String)> {
  TodayMotivationFamily._()
    : super(
        retry: null,
        name: r'todayMotivationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Günün kartı. [day]: 'YYYY-MM-DD'; [locale]: 'tr' / 'en'.

  TodayMotivationProvider call(String day, String locale) =>
      TodayMotivationProvider._(argument: (day, locale), from: this);

  @override
  String toString() => r'todayMotivationProvider';
}
