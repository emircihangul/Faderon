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
