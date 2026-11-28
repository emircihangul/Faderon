import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/db/app_database.dart';
import 'package:faderon/core/db/enums.dart';
import 'package:faderon/core/db/seed/food_seed.dart';
import 'package:faderon/core/utils/dates.dart';
import 'package:faderon/core/utils/units.dart';
import 'package:faderon/features/nutrition/data/nutrition_models.dart';
import 'package:faderon/features/nutrition/data/nutrition_repository.dart';
import 'package:faderon/features/nutrition/presentation/portion_sheet.dart';

import 'nutrition_test_seed.dart';

void main() {
  const today = '2026-11-24';

  DateTime at(String day, [int hour = 12]) {
    final d = parseDayKey(day);
    return DateTime(d.year, d.month, d.day, hour);
  }

  late AppDatabase db;
  late NutritionRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = NutritionRepository(db.nutritionDao, clock: () => at(today));
    await seedFoods(db, testFoodSeed());
  });
  tearDown(() => db.close());

  Future<List<FoodItem>> foods() => repo.watchFoods('tr', 'tr').first;
  Future<FoodItem> food(String id) async =>
      (await foods()).firstWhere((f) => f.id == id);
  Future<NutritionDay> day([String d = today]) => repo.watchDay(d, 'tr').first;

  group('öğün kaydı', () {
    test('porsiyonla ve gramla ekle, toplamlar, snapshot', () async {
      final soup = await food(lentilSoupId);
      final chicken = await food(chickenId);

      await repo.addEntry(
          food: soup,
          meal: MealType.lunch,
          portion: soup.defaultPortion,
          count: 1.5);
      await repo.addEntry(
          food: chicken, meal: MealType.dinner, grams: 200, at: at(today, 19));

      final d = await day();
      expect(d.entries, hasLength(2));
      final e = d.entries.first;
      expect(e.foodName, 'Mercimek Çorbası');
      expect(e.grams, 375);
      expect(e.portionLabel, 'kase');
      expect(e.portionCount, 1.5);
      expect(e.macros.kcal, closeTo(63 * 3.75, 1e-9));
      expect(d.entries.last.grams, 200);
      expect(d.entries.last.portionLabel, isNull);
      expect(d.totals.kcal, closeTo(236.25 + 330, 1e-9));
      expect(d.totalOf(MealType.lunch).kcal, closeTo(236.25, 1e-9));
      expect(d.of(MealType.dinner), hasLength(1));
      expect(d.last!.foodId, chickenId);

      // Besin değeri sonradan değişse de kayıt değişmez.
      await seedFoods(db, testFoodSeed(version: 2));
      expect((await day()).totals.kcal, closeTo(566.25, 1e-9));
    });

    test('geçersiz miktar reddedilir', () async {
      final soup = await food(lentilSoupId);
      expect(
          () => repo.addEntry(food: soup, meal: MealType.lunch, grams: 0),
          throwsArgumentError);
      expect(
          () => repo.addEntry(
              food: soup,
              meal: MealType.lunch,
              portion: soup.defaultPortion,
              count: 0),
          throwsArgumentError);
    });

    test('geri al, sil, öğün değiştir; başka gün ayrı', () async {
      final rice = await food(riceId);
      await repo.addEntry(
          food: rice, meal: MealType.lunch, portion: rice.defaultPortion);
      await repo.addEntry(
          food: rice, meal: MealType.lunch, grams: 50, at: at(today, 13));
      await repo.addEntry(
          food: rice,
          meal: MealType.lunch,
          grams: 80,
          at: at(addDays(today, -1)));

      expect(await repo.undoLast(today), isTrue);
      var d = await day();
      expect(d.entries.map((e) => e.grams), [150]);

      await repo.moveEntry(d.entries.single.id, MealType.dinner);
      d = await day();
      expect(d.entries.single.meal, MealType.dinner);

      await repo.deleteEntry(d.entries.single.id);
      expect((await day()).entries, isEmpty);
      expect(await repo.undoLast(today), isFalse);
      expect((await day(addDays(today, -1))).entries, hasLength(1));
    });
  });

  group('hedefler', () {
    test('varsayılan, sonra kaydedilen; geçmiş gün eski hedefle', () async {
      var d = await day();
      expect(d.goals.isDefault, isTrue);
      expect(d.goals.kcal, NutritionRepository.defaultGoals.kcal);
      expect(d.remainingKcal, 2000);

      await repo.setGoals(kcal: 2500, protein: 160, carbs: 280, fat: 80);
      d = await day();
      expect(d.goals.isDefault, isFalse);
      expect(d.goals.kcal, 2500);
      expect(d.goals.protein, 160);
      expect((await day(addDays(today, -1))).goals.isDefault, isTrue);

      expect(
          () => repo.setGoals(kcal: 100, protein: 0, carbs: 0, fat: 0),
          throwsArgumentError);
    });
  });

  group('kendi besinin', () {
    test('ekle, porsiyonuyla listede, arşivle', () async {
      final id = await repo.addCustomFood(
          name: '  Annemin Böreği ',
          kcal: 320,
          protein: 9,
          carbs: 30,
          fat: 18,
          servingGrams: 120);
      var f = (await foods()).firstWhere((f) => f.id == id);
      expect(f.name, 'Annemin Böreği');
      expect(f.isCustom, isTrue);
      expect(f.defaultPortion!.grams, 120);
      expect(f.defaultPortion!.label, 'porsiyon');

      await repo.addEntry(
          food: f, meal: MealType.snack, portion: f.defaultPortion);
      await repo.archiveFood(id);
      expect((await foods()).any((f) => f.id == id), isFalse);
      // Geçmiş kayıt adıyla kalır.
      expect((await day()).entries.single.foodName, 'Annemin Böreği');

      // Hazır besin arşivlenemez.
      await expectLater(repo.archiveFood(riceId), throwsArgumentError);
    });

    test('geçersiz değerler', () {
      expect(() => repo.addCustomFood(name: ' ', kcal: 100), throwsArgumentError);
      expect(() => repo.addCustomFood(name: 'X', kcal: -1), throwsArgumentError);
      expect(
          () => repo.addCustomFood(name: 'X', kcal: 100, protein: 60, carbs: 50),
          throwsArgumentError);
    });
  });

  test('sık kullanılanlar: en çok eklenen önce, besin başına bir pad', () async {
    final soup = await food(lentilSoupId);
    final rice = await food(riceId);
    final chicken = await food(chickenId);
    for (var i = 0; i < 3; i++) {
      await repo.addEntry(
          food: rice,
          meal: MealType.lunch,
          portion: rice.defaultPortion,
          at: at(addDays(today, -i)));
    }
    await repo.addEntry(
        food: rice, meal: MealType.lunch, grams: 40); // daha az kullanılan
    await repo.addEntry(
        food: soup, meal: MealType.lunch, portion: soup.portions[1], count: 2);
    await repo.addEntry(
        food: chicken,
        meal: MealType.dinner,
        grams: 150,
        at: at(addDays(today, -(NutritionRepository.frequentWindowDays + 5))));

    final f = await repo.frequentFoods(today, await foods());
    expect(f.map((e) => e.food.id), [riceId, lentilSoupId]);
    expect(f.first.times, 3);
    expect(f.first.portion!.unitKey, 'serving');
    expect(f[1].portion!.unitKey, soup.portions[1].unitKey);
    expect(f[1].count, 2);
    expect(f[1].grams, soup.portions[1].grams * 2);
  });

  group('saf yardımcılar', () {
    test('arama: Türkçe karakter, alaka sırası, filtre', () async {
      final all = await foods();
      expect(searchFoods(all, query: 'tavuk').map((f) => f.id), [chickenId]);
      expect(searchFoods(all, query: 'MERCIMEK').single.id, lentilSoupId);
      expect(searchFoods(all, query: 'pilav').single.id, riceId); // takma ad
      expect(searchFoods(all, query: 'lentil soup').single.id, lentilSoupId);
      expect(searchFoods(all, filter: FoodFilter.dishes).map((f) => f.id),
          [lentilSoupId]);
      expect(searchFoods(all, filter: FoodFilter.mine), isEmpty);
      expect(searchFoods(all, limit: 2), hasLength(2));
    });

    test('alaka: adı sorguyla başlayan önce', () {
      FoodItem item(String id, String name, {String? aliases}) => FoodItem(
            id: id,
            name: name,
            searchAliases: aliases,
            kind: FoodKind.basic,
            isCustom: false,
            per100g: Macros.zero,
          );
      final all = [
        item('a', 'Pilav Üstü Tavuk'),
        item('b', 'Tavuk Göğsü'),
        item('c', 'Tavuklu Pilav'),
        item('d', 'Sezar Salata', aliases: 'tavuklu'),
        item('e', 'Tavuk'),
      ];
      expect(searchFoods(all, query: 'tavuk').map((f) => f.id),
          ['e', 'b', 'c', 'a', 'd']);
    });

    test('fit filtresi: sporcu grubu ya da "sporcu" takma adı', () {
      FoodItem item(String id, {String? group, String? aliases}) => FoodItem(
            id: id,
            name: id,
            searchAliases: aliases,
            kind: FoodKind.basic,
            group: group,
            isCustom: false,
            per100g: Macros.zero,
          );
      final all = [
        item('whey', group: 'sports'),
        item('tavuk', group: 'poultry', aliases: 'tavuk haşlama, sporcu'),
        item('baklava', group: 'dish'),
      ];
      expect(searchFoods(all, filter: FoodFilter.fit).map((f) => f.id),
          ['tavuk', 'whey']);
    });

    test('öğün saati, bölge, adet adımı', () {
      expect(mealForHour(8), MealType.breakfast);
      expect(mealForHour(13), MealType.lunch);
      expect(mealForHour(19), MealType.dinner);
      expect(mealForHour(23), MealType.snack);
      expect(mealForHour(2), MealType.snack);
      expect(portionRegion('tr', UnitSystem.metric), 'tr');
      expect(portionRegion('en', UnitSystem.imperial), 'us');
      expect(portionRegion('en', UnitSystem.metric), isNull);
      expect(PortionSheet.stepCount(1, true), 1.5);
      expect(PortionSheet.stepCount(0.5, false), 0.25);
      expect(PortionSheet.stepCount(0.25, true), 0.5);
      expect(PortionSheet.stepCount(0.25, false), 0.25);
      // Adetli birimler (yumurta) tam sayı adımla, en az 1.
      expect(PortionSheet.stepCount(1, true, whole: true), 2);
      expect(PortionSheet.stepCount(2, false, whole: true), 1);
      expect(PortionSheet.stepCount(1, false, whole: true), 1);
      expect(PortionSheet.stepCount(1.5, true, whole: true), 2);
      expect(PortionSheet.isWhole('piece_m'), isTrue);
      expect(PortionSheet.isWhole('ladle'), isFalse);
    });
  });
}
