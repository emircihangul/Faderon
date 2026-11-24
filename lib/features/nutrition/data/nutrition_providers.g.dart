// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(nutritionRepository)
final nutritionRepositoryProvider = NutritionRepositoryProvider._();

final class NutritionRepositoryProvider
    extends
        $FunctionalProvider<
          NutritionRepository,
          NutritionRepository,
          NutritionRepository
        >
    with $Provider<NutritionRepository> {
  NutritionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nutritionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nutritionRepositoryHash();

  @$internal
  @override
  $ProviderElement<NutritionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NutritionRepository create(Ref ref) {
    return nutritionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NutritionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NutritionRepository>(value),
    );
  }
}

String _$nutritionRepositoryHash() =>
    r'60e6429c6e82804a347f9b87e059e763aae6e089';

/// Tüm besinler. [locale]: 'tr' / 'en'; [region]: porsiyon sıralaması
/// ('tr', 'us' ya da null — bkz. portionRegion).

@ProviderFor(foodList)
final foodListProvider = FoodListFamily._();

/// Tüm besinler. [locale]: 'tr' / 'en'; [region]: porsiyon sıralaması
/// ('tr', 'us' ya da null — bkz. portionRegion).

final class FoodListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FoodItem>>,
          List<FoodItem>,
          Stream<List<FoodItem>>
        >
    with $FutureModifier<List<FoodItem>>, $StreamProvider<List<FoodItem>> {
  /// Tüm besinler. [locale]: 'tr' / 'en'; [region]: porsiyon sıralaması
  /// ('tr', 'us' ya da null — bkz. portionRegion).
  FoodListProvider._({
    required FoodListFamily super.from,
    required (String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'foodListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$foodListHash();

  @override
  String toString() {
    return r'foodListProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<FoodItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FoodItem>> create(Ref ref) {
    final argument = this.argument as (String, String?);
    return foodList(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is FoodListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$foodListHash() => r'6c06502fbd9c5869b2b2db249e381fb49fa6a497';

/// Tüm besinler. [locale]: 'tr' / 'en'; [region]: porsiyon sıralaması
/// ('tr', 'us' ya da null — bkz. portionRegion).

final class FoodListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<FoodItem>>, (String, String?)> {
  FoodListFamily._()
    : super(
        retry: null,
        name: r'foodListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Tüm besinler. [locale]: 'tr' / 'en'; [region]: porsiyon sıralaması
  /// ('tr', 'us' ya da null — bkz. portionRegion).

  FoodListProvider call(String locale, String? region) =>
      FoodListProvider._(argument: (locale, region), from: this);

  @override
  String toString() => r'foodListProvider';
}

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

@ProviderFor(nutritionDay)
final nutritionDayProvider = NutritionDayFamily._();

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

final class NutritionDayProvider
    extends
        $FunctionalProvider<
          AsyncValue<NutritionDay>,
          NutritionDay,
          Stream<NutritionDay>
        >
    with $FutureModifier<NutritionDay>, $StreamProvider<NutritionDay> {
  /// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).
  NutritionDayProvider._({
    required NutritionDayFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'nutritionDayProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$nutritionDayHash();

  @override
  String toString() {
    return r'nutritionDayProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<NutritionDay> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NutritionDay> create(Ref ref) {
    final argument = this.argument as (String, String);
    return nutritionDay(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is NutritionDayProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$nutritionDayHash() => r'de06b0c834286d4240ee259d199dbcc7a275aebf';

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

final class NutritionDayFamily extends $Family
    with $FunctionalFamilyOverride<Stream<NutritionDay>, (String, String)> {
  NutritionDayFamily._()
    : super(
        retry: null,
        name: r'nutritionDayProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).

  NutritionDayProvider call(String day, String locale) =>
      NutritionDayProvider._(argument: (day, locale), from: this);

  @override
  String toString() => r'nutritionDayProvider';
}

/// Pad ızgarası: sık kullanılanlar. Gün kaydı ya da besin listesi değişince
/// yeniden hesaplanır.

@ProviderFor(frequentFoods)
final frequentFoodsProvider = FrequentFoodsFamily._();

/// Pad ızgarası: sık kullanılanlar. Gün kaydı ya da besin listesi değişince
/// yeniden hesaplanır.

final class FrequentFoodsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FrequentFood>>,
          List<FrequentFood>,
          FutureOr<List<FrequentFood>>
        >
    with
        $FutureModifier<List<FrequentFood>>,
        $FutureProvider<List<FrequentFood>> {
  /// Pad ızgarası: sık kullanılanlar. Gün kaydı ya da besin listesi değişince
  /// yeniden hesaplanır.
  FrequentFoodsProvider._({
    required FrequentFoodsFamily super.from,
    required (String, String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'frequentFoodsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$frequentFoodsHash();

  @override
  String toString() {
    return r'frequentFoodsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<FrequentFood>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FrequentFood>> create(Ref ref) {
    final argument = this.argument as (String, String, String?);
    return frequentFoods(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is FrequentFoodsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$frequentFoodsHash() => r'6519952a38af7deed8cdc1c1f57c38d35f83633b';

/// Pad ızgarası: sık kullanılanlar. Gün kaydı ya da besin listesi değişince
/// yeniden hesaplanır.

final class FrequentFoodsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<FrequentFood>>,
          (String, String, String?)
        > {
  FrequentFoodsFamily._()
    : super(
        retry: null,
        name: r'frequentFoodsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Pad ızgarası: sık kullanılanlar. Gün kaydı ya da besin listesi değişince
  /// yeniden hesaplanır.

  FrequentFoodsProvider call(String day, String locale, String? region) =>
      FrequentFoodsProvider._(argument: (day, locale, region), from: this);

  @override
  String toString() => r'frequentFoodsProvider';
}
