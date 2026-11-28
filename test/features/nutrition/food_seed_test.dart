import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/db/app_database.dart';
import 'package:faderon/core/db/seed/food_seed.dart';
import 'package:faderon/features/nutrition/data/nutrition_repository.dart';

import 'nutrition_test_seed.dart';

void main() {
  group('assets/seed/foods.json', () {
    final seed =
        FoodSeed.fromJsonString(File(FoodSeed.assetPath).readAsStringSync());
    final unitKeys = {for (final u in seed.units) u.key};

    test('yaklaşık 500 besin, ID\'ler benzersiz', () {
      expect(seed.foods.length, greaterThanOrEqualTo(450));
      expect(seed.foods.map((f) => f.id).toSet().length, seed.foods.length);
    });

    test('her besinin TR ve EN adı var, adlar her dilde benzersiz', () {
      for (final locale in ['en', 'tr']) {
        final names = <String>{};
        for (final f in seed.foods) {
          final n = f.names[locale]?.name;
          expect(n, isNotEmpty, reason: '${f.id} $locale');
          expect(names.add(n!.toLowerCase()), isTrue, reason: n);
        }
      }
    });

    test('her besinde tam bir varsayılan porsiyon, birimler tanımlı', () {
      for (final f in seed.foods) {
        expect(f.portions.where((p) => p.isDefault), hasLength(1),
            reason: f.id);
        for (final p in f.portions) {
          expect(unitKeys, contains(p.unit), reason: '${f.id} ${p.unit}');
          expect(p.grams, greaterThan(0));
        }
      }
    });

    test('birimlerin TR ve EN adı var', () {
      for (final u in seed.units) {
        expect(u.names['en'], isNotEmpty, reason: u.key);
        expect(u.names['tr'], isNotEmpty, reason: u.key);
      }
    });

    test('değerler makul', () {
      for (final f in seed.foods) {
        expect(f.kcal, inInclusiveRange(0, 902), reason: f.id);
        expect(f.protein + f.carbs + f.fat, lessThanOrEqualTo(101),
            reason: f.id);
      }
    });
  });

  group('veritabanına yükleme', () {
    late AppDatabase db;
    late NutritionRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = NutritionRepository(db.nutritionDao);
    });
    tearDown(() => db.close());

    test('aynı sürüm ikinci kez yüklenmez, yeni sürüm günceller', () async {
      expect(await seedFoods(db, testFoodSeed()), isTrue);
      expect(await seedFoods(db, testFoodSeed()), isFalse);

      var foods = await repo.watchFoods('tr', 'tr').first;
      expect(foods, hasLength(3));
      final soup = foods.firstWhere((f) => f.id == lentilSoupId);
      expect(soup.name, 'Mercimek Çorbası');
      // Varsayılan → TR bölgesi (kepçe) → her yerde → başka bölge (cup)
      expect(soup.portions.map((p) => p.unitKey), ['bowl', 'ladle', 'cup']);
      expect(soup.portions.first.label, 'kase');

      expect(
          await seedFoods(db, testFoodSeed(version: 2, soupTr: 'Mercimek')),
          isTrue);
      foods = await repo.watchFoods('tr', 'tr').first;
      expect(foods.firstWhere((f) => f.id == lentilSoupId).name, 'Mercimek');
      // Porsiyonlar yeniden yazıldı, çoğalmadı.
      expect(foods.firstWhere((f) => f.id == lentilSoupId).portions,
          hasLength(3));
    });

    test('İngilizce adlar ve US bölgesi', () async {
      await seedFoods(db, testFoodSeed());
      final foods = await repo.watchFoods('en', 'us').first;
      final soup = foods.firstWhere((f) => f.id == lentilSoupId);
      expect(soup.name, 'Red Lentil Soup');
      expect(soup.portions.map((p) => p.unitKey), ['bowl', 'cup', 'ladle']);
    });

    test('gerçek dosya hatasız yüklenir', () async {
      final seed =
          FoodSeed.fromJsonString(File(FoodSeed.assetPath).readAsStringSync());
      expect(await seedFoods(db, seed), isTrue);
      final foods = await repo.watchFoods('tr', 'tr').first;
      expect(foods, hasLength(seed.foods.length));
      expect(foods.every((f) => f.portions.isNotEmpty), isTrue);
    });
  });
}
