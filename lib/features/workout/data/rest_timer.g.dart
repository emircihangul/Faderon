// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rest_timer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dinlenme sayacı. Uygulama içinde ekrandan çıkılsa da çalışmaya devam eder
/// (bitiş anını tutar, saymaz). Son ayarlanan süre bir sonraki sete taşınır.

@ProviderFor(RestTimer)
final restTimerProvider = RestTimerProvider._();

/// Dinlenme sayacı. Uygulama içinde ekrandan çıkılsa da çalışmaya devam eder
/// (bitiş anını tutar, saymaz). Son ayarlanan süre bir sonraki sete taşınır.
final class RestTimerProvider extends $NotifierProvider<RestTimer, RestState> {
  /// Dinlenme sayacı. Uygulama içinde ekrandan çıkılsa da çalışmaya devam eder
  /// (bitiş anını tutar, saymaz). Son ayarlanan süre bir sonraki sete taşınır.
  RestTimerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'restTimerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$restTimerHash();

  @$internal
  @override
  RestTimer create() => RestTimer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RestState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RestState>(value),
    );
  }
}

String _$restTimerHash() => r'db47cd74daa57f575a3224776ca99b2b2ac4a91b';

/// Dinlenme sayacı. Uygulama içinde ekrandan çıkılsa da çalışmaya devam eder
/// (bitiş anını tutar, saymaz). Son ayarlanan süre bir sonraki sete taşınır.

abstract class _$RestTimer extends $Notifier<RestState> {
  RestState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RestState, RestState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RestState, RestState>,
              RestState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
