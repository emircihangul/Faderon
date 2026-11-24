// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habits_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(habitsRepository)
final habitsRepositoryProvider = HabitsRepositoryProvider._();

final class HabitsRepositoryProvider
    extends
        $FunctionalProvider<
          HabitsRepository,
          HabitsRepository,
          HabitsRepository
        >
    with $Provider<HabitsRepository> {
  HabitsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitsRepositoryHash();

  @$internal
  @override
  $ProviderElement<HabitsRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HabitsRepository create(Ref ref) {
    return habitsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HabitsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HabitsRepository>(value),
    );
  }
}

String _$habitsRepositoryHash() => r'e8f86165ed14eea2bc49521a8491f66308a02ca3';

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

@ProviderFor(waterStatus)
final waterStatusProvider = WaterStatusFamily._();

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

final class WaterStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<WaterStatus>,
          WaterStatus,
          Stream<WaterStatus>
        >
    with $FutureModifier<WaterStatus>, $StreamProvider<WaterStatus> {
  /// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).
  WaterStatusProvider._({
    required WaterStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'waterStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$waterStatusHash();

  @override
  String toString() {
    return r'waterStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<WaterStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<WaterStatus> create(Ref ref) {
    final argument = this.argument as String;
    return waterStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WaterStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$waterStatusHash() => r'10699c81e89f5f6d46c7b8d247d865a8b4fc1599';

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

final class WaterStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<WaterStatus>, String> {
  WaterStatusFamily._()
    : super(
        retry: null,
        name: r'waterStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

  WaterStatusProvider call(String day) =>
      WaterStatusProvider._(argument: day, from: this);

  @override
  String toString() => r'waterStatusProvider';
}

@ProviderFor(habitStatuses)
final habitStatusesProvider = HabitStatusesFamily._();

final class HabitStatusesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HabitStatus>>,
          List<HabitStatus>,
          Stream<List<HabitStatus>>
        >
    with
        $FutureModifier<List<HabitStatus>>,
        $StreamProvider<List<HabitStatus>> {
  HabitStatusesProvider._({
    required HabitStatusesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'habitStatusesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitStatusesHash();

  @override
  String toString() {
    return r'habitStatusesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<HabitStatus>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<HabitStatus>> create(Ref ref) {
    final argument = this.argument as String;
    return habitStatuses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitStatusesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitStatusesHash() => r'f30eeb820db345305d71cf95ac26e7f4259c63e4';

final class HabitStatusesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<HabitStatus>>, String> {
  HabitStatusesFamily._()
    : super(
        retry: null,
        name: r'habitStatusesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HabitStatusesProvider call(String day) =>
      HabitStatusesProvider._(argument: day, from: this);

  @override
  String toString() => r'habitStatusesProvider';
}

@ProviderFor(sleepStatus)
final sleepStatusProvider = SleepStatusFamily._();

final class SleepStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<SleepStatus>,
          SleepStatus,
          Stream<SleepStatus>
        >
    with $FutureModifier<SleepStatus>, $StreamProvider<SleepStatus> {
  SleepStatusProvider._({
    required SleepStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sleepStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sleepStatusHash();

  @override
  String toString() {
    return r'sleepStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SleepStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<SleepStatus> create(Ref ref) {
    final argument = this.argument as String;
    return sleepStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SleepStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sleepStatusHash() => r'ba54c5e0022019ad2aef03e160e376a1a42ae6d6';

final class SleepStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SleepStatus>, String> {
  SleepStatusFamily._()
    : super(
        retry: null,
        name: r'sleepStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SleepStatusProvider call(String day) =>
      SleepStatusProvider._(argument: day, from: this);

  @override
  String toString() => r'sleepStatusProvider';
}

/// Zor gün durumu ve bu ayki hak.

@ProviderFor(easyDayStatus)
final easyDayStatusProvider = EasyDayStatusFamily._();

/// Zor gün durumu ve bu ayki hak.

final class EasyDayStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<EasyDayStatus>,
          EasyDayStatus,
          Stream<EasyDayStatus>
        >
    with $FutureModifier<EasyDayStatus>, $StreamProvider<EasyDayStatus> {
  /// Zor gün durumu ve bu ayki hak.
  EasyDayStatusProvider._({
    required EasyDayStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'easyDayStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$easyDayStatusHash();

  @override
  String toString() {
    return r'easyDayStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<EasyDayStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<EasyDayStatus> create(Ref ref) {
    final argument = this.argument as String;
    return easyDayStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EasyDayStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$easyDayStatusHash() => r'56c5f13baecaea8ebd66c57ca5c0c48ee36d47bc';

/// Zor gün durumu ve bu ayki hak.

final class EasyDayStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<EasyDayStatus>, String> {
  EasyDayStatusFamily._()
    : super(
        retry: null,
        name: r'easyDayStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Zor gün durumu ve bu ayki hak.

  EasyDayStatusProvider call(String day) =>
      EasyDayStatusProvider._(argument: day, from: this);

  @override
  String toString() => r'easyDayStatusProvider';
}
