import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/database_provider.dart';
import 'nutrition_models.dart';
import 'nutrition_repository.dart';

part 'nutrition_providers.g.dart';

@Riverpod(keepAlive: true)
NutritionRepository nutritionRepository(Ref ref) =>
    NutritionRepository(ref.watch(appDatabaseProvider).nutritionDao);

/// Tüm besinler. [locale]: 'tr' / 'en'; [region]: porsiyon sıralaması
/// ('tr', 'us' ya da null — bkz. portionRegion).
@riverpod
Stream<List<FoodItem>> foodList(Ref ref, String locale, String? region) =>
    ref.watch(nutritionRepositoryProvider).watchFoods(locale, region);

/// [day]: 'YYYY-MM-DD' (genelde `todayKey()`).
@riverpod
Stream<NutritionDay> nutritionDay(Ref ref, String day, String locale) =>
    ref.watch(nutritionRepositoryProvider).watchDay(day, locale);

/// Pad ızgarası: sık kullanılanlar. Gün kaydı ya da besin listesi değişince
/// yeniden hesaplanır.
@riverpod
Future<List<FrequentFood>> frequentFoods(
    Ref ref, String day, String locale, String? region) async {
  final foods = await ref.watch(foodListProvider(locale, region).future);
  // Bugünün kayıtları değişince de güncellensin.
  await ref.watch(nutritionDayProvider(day, locale).future);
  return ref.read(nutritionRepositoryProvider).frequentFoods(day, foods);
}
