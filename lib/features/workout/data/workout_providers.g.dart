// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(workoutRepository)
final workoutRepositoryProvider = WorkoutRepositoryProvider._();

final class WorkoutRepositoryProvider
    extends
        $FunctionalProvider<
          WorkoutRepository,
          WorkoutRepository,
          WorkoutRepository
        >
    with $Provider<WorkoutRepository> {
  WorkoutRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutRepositoryHash();

  @$internal
  @override
  $ProviderElement<WorkoutRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WorkoutRepository create(Ref ref) {
    return workoutRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkoutRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkoutRepository>(value),
    );
  }
}

String _$workoutRepositoryHash() => r'c1e2c5914d537070637f9477abaa4a0d8b2cf292';

/// [locale]: ekranda kullanılan dil kodu ('tr' / 'en').

@ProviderFor(exerciseList)
final exerciseListProvider = ExerciseListFamily._();

/// [locale]: ekranda kullanılan dil kodu ('tr' / 'en').

final class ExerciseListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExerciseItem>>,
          List<ExerciseItem>,
          Stream<List<ExerciseItem>>
        >
    with
        $FutureModifier<List<ExerciseItem>>,
        $StreamProvider<List<ExerciseItem>> {
  /// [locale]: ekranda kullanılan dil kodu ('tr' / 'en').
  ExerciseListProvider._({
    required ExerciseListFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'exerciseListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$exerciseListHash();

  @override
  String toString() {
    return r'exerciseListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ExerciseItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExerciseItem>> create(Ref ref) {
    final argument = this.argument as String;
    return exerciseList(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ExerciseListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exerciseListHash() => r'b66eae02a7077eb7fde3b3a13852ff904f8365f1';

/// [locale]: ekranda kullanılan dil kodu ('tr' / 'en').

final class ExerciseListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<ExerciseItem>>, String> {
  ExerciseListFamily._()
    : super(
        retry: null,
        name: r'exerciseListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [locale]: ekranda kullanılan dil kodu ('tr' / 'en').

  ExerciseListProvider call(String locale) =>
      ExerciseListProvider._(argument: locale, from: this);

  @override
  String toString() => r'exerciseListProvider';
}

/// Devam eden antrenman (yoksa null).

@ProviderFor(activeWorkout)
final activeWorkoutProvider = ActiveWorkoutFamily._();

/// Devam eden antrenman (yoksa null).

final class ActiveWorkoutProvider
    extends
        $FunctionalProvider<
          AsyncValue<WorkoutSession?>,
          WorkoutSession?,
          Stream<WorkoutSession?>
        >
    with $FutureModifier<WorkoutSession?>, $StreamProvider<WorkoutSession?> {
  /// Devam eden antrenman (yoksa null).
  ActiveWorkoutProvider._({
    required ActiveWorkoutFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'activeWorkoutProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activeWorkoutHash();

  @override
  String toString() {
    return r'activeWorkoutProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<WorkoutSession?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<WorkoutSession?> create(Ref ref) {
    final argument = this.argument as String;
    return activeWorkout(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ActiveWorkoutProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activeWorkoutHash() => r'74fc04cab9b5e421cb00a601963758a00a32b348';

/// Devam eden antrenman (yoksa null).

final class ActiveWorkoutFamily extends $Family
    with $FunctionalFamilyOverride<Stream<WorkoutSession?>, String> {
  ActiveWorkoutFamily._()
    : super(
        retry: null,
        name: r'activeWorkoutProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Devam eden antrenman (yoksa null).

  ActiveWorkoutProvider call(String locale) =>
      ActiveWorkoutProvider._(argument: locale, from: this);

  @override
  String toString() => r'activeWorkoutProvider';
}

/// Bitmiş antrenmanlar, yeniden eskiye.

@ProviderFor(workoutHistory)
final workoutHistoryProvider = WorkoutHistoryFamily._();

/// Bitmiş antrenmanlar, yeniden eskiye.

final class WorkoutHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkoutSession>>,
          List<WorkoutSession>,
          Stream<List<WorkoutSession>>
        >
    with
        $FutureModifier<List<WorkoutSession>>,
        $StreamProvider<List<WorkoutSession>> {
  /// Bitmiş antrenmanlar, yeniden eskiye.
  WorkoutHistoryProvider._({
    required WorkoutHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workoutHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workoutHistoryHash();

  @override
  String toString() {
    return r'workoutHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<WorkoutSession>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WorkoutSession>> create(Ref ref) {
    final argument = this.argument as String;
    return workoutHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkoutHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workoutHistoryHash() => r'b614e79e85caf442c68801330cfd2840d526394d';

/// Bitmiş antrenmanlar, yeniden eskiye.

final class WorkoutHistoryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<WorkoutSession>>, String> {
  WorkoutHistoryFamily._()
    : super(
        retry: null,
        name: r'workoutHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Bitmiş antrenmanlar, yeniden eskiye.

  WorkoutHistoryProvider call(String locale) =>
      WorkoutHistoryProvider._(argument: locale, from: this);

  @override
  String toString() => r'workoutHistoryProvider';
}

/// Tek antrenman (geçmiş detayı).

@ProviderFor(workoutDetail)
final workoutDetailProvider = WorkoutDetailFamily._();

/// Tek antrenman (geçmiş detayı).

final class WorkoutDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<WorkoutSession?>,
          WorkoutSession?,
          Stream<WorkoutSession?>
        >
    with $FutureModifier<WorkoutSession?>, $StreamProvider<WorkoutSession?> {
  /// Tek antrenman (geçmiş detayı).
  WorkoutDetailProvider._({
    required WorkoutDetailFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'workoutDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workoutDetailHash();

  @override
  String toString() {
    return r'workoutDetailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<WorkoutSession?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<WorkoutSession?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return workoutDetail(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkoutDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workoutDetailHash() => r'9ebbdc5eab04ef773c034e9757934f6b004cbbef';

/// Tek antrenman (geçmiş detayı).

final class WorkoutDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<WorkoutSession?>, (String, String)> {
  WorkoutDetailFamily._()
    : super(
        retry: null,
        name: r'workoutDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Tek antrenman (geçmiş detayı).

  WorkoutDetailProvider call(String id, String locale) =>
      WorkoutDetailProvider._(argument: (id, locale), from: this);

  @override
  String toString() => r'workoutDetailProvider';
}

/// Egzersizin "geçen sefer"i ve rekoru.

@ProviderFor(exerciseHistory)
final exerciseHistoryProvider = ExerciseHistoryFamily._();

/// Egzersizin "geçen sefer"i ve rekoru.

final class ExerciseHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ExerciseHistory>,
          ExerciseHistory,
          FutureOr<ExerciseHistory>
        >
    with $FutureModifier<ExerciseHistory>, $FutureProvider<ExerciseHistory> {
  /// Egzersizin "geçen sefer"i ve rekoru.
  ExerciseHistoryProvider._({
    required ExerciseHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'exerciseHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$exerciseHistoryHash();

  @override
  String toString() {
    return r'exerciseHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ExerciseHistory> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ExerciseHistory> create(Ref ref) {
    final argument = this.argument as String;
    return exerciseHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ExerciseHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exerciseHistoryHash() => r'9b5968f97151f57c9d2514dce09740bb2e4c3767';

/// Egzersizin "geçen sefer"i ve rekoru.

final class ExerciseHistoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ExerciseHistory>, String> {
  ExerciseHistoryFamily._()
    : super(
        retry: null,
        name: r'exerciseHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Egzersizin "geçen sefer"i ve rekoru.

  ExerciseHistoryProvider call(String exerciseId) =>
      ExerciseHistoryProvider._(argument: exerciseId, from: this);

  @override
  String toString() => r'exerciseHistoryProvider';
}
