// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bodyRepository)
final bodyRepositoryProvider = BodyRepositoryProvider._();

final class BodyRepositoryProvider
    extends $FunctionalProvider<BodyRepository, BodyRepository, BodyRepository>
    with $Provider<BodyRepository> {
  BodyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bodyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodyRepositoryHash();

  @$internal
  @override
  $ProviderElement<BodyRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BodyRepository create(Ref ref) {
    return bodyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BodyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BodyRepository>(value),
    );
  }
}

String _$bodyRepositoryHash() => r'efc80390787f5d8b4da08ba055d0adde6c8d1c08';

/// Her ölçü türünün son iki kaydı (ölçü seçme tuşları).

@ProviderFor(bodySummaries)
final bodySummariesProvider = BodySummariesProvider._();

/// Her ölçü türünün son iki kaydı (ölçü seçme tuşları).

final class BodySummariesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BodyMetricSummary>>,
          List<BodyMetricSummary>,
          Stream<List<BodyMetricSummary>>
        >
    with
        $FutureModifier<List<BodyMetricSummary>>,
        $StreamProvider<List<BodyMetricSummary>> {
  /// Her ölçü türünün son iki kaydı (ölçü seçme tuşları).
  BodySummariesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bodySummariesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodySummariesHash();

  @$internal
  @override
  $StreamProviderElement<List<BodyMetricSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BodyMetricSummary>> create(Ref ref) {
    return bodySummaries(ref);
  }
}

String _$bodySummariesHash() => r'a01ff94d54f5381717aee90e48cacc89cf09d182';

/// Seçili ölçünün son 10 kaydı, eskiden yeniye.

@ProviderFor(bodyHistory)
final bodyHistoryProvider = BodyHistoryFamily._();

/// Seçili ölçünün son 10 kaydı, eskiden yeniye.

final class BodyHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BodyEntry>>,
          List<BodyEntry>,
          Stream<List<BodyEntry>>
        >
    with $FutureModifier<List<BodyEntry>>, $StreamProvider<List<BodyEntry>> {
  /// Seçili ölçünün son 10 kaydı, eskiden yeniye.
  BodyHistoryProvider._({
    required BodyHistoryFamily super.from,
    required BodyMetric super.argument,
  }) : super(
         retry: null,
         name: r'bodyHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bodyHistoryHash();

  @override
  String toString() {
    return r'bodyHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<BodyEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BodyEntry>> create(Ref ref) {
    final argument = this.argument as BodyMetric;
    return bodyHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BodyHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bodyHistoryHash() => r'da483dbf0bde76f1ba02fb430483d5da474ea4a3';

/// Seçili ölçünün son 10 kaydı, eskiden yeniye.

final class BodyHistoryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<BodyEntry>>, BodyMetric> {
  BodyHistoryFamily._()
    : super(
        retry: null,
        name: r'bodyHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Seçili ölçünün son 10 kaydı, eskiden yeniye.

  BodyHistoryProvider call(BodyMetric metric) =>
      BodyHistoryProvider._(argument: metric, from: this);

  @override
  String toString() => r'bodyHistoryProvider';
}

/// Hedef kilo (kg), Ayarlar'daki hedeflerden. Girilmemiş ya da kaldırılmışsa
/// null.

@ProviderFor(targetWeightKg)
final targetWeightKgProvider = TargetWeightKgProvider._();

/// Hedef kilo (kg), Ayarlar'daki hedeflerden. Girilmemiş ya da kaldırılmışsa
/// null.

final class TargetWeightKgProvider
    extends $FunctionalProvider<AsyncValue<double?>, double?, Stream<double?>>
    with $FutureModifier<double?>, $StreamProvider<double?> {
  /// Hedef kilo (kg), Ayarlar'daki hedeflerden. Girilmemiş ya da kaldırılmışsa
  /// null.
  TargetWeightKgProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'targetWeightKgProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$targetWeightKgHash();

  @$internal
  @override
  $StreamProviderElement<double?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<double?> create(Ref ref) {
    return targetWeightKg(ref);
  }
}

String _$targetWeightKgHash() => r'bd96bce19ef08a58f147e5c801d2fb5f5f744f56';
