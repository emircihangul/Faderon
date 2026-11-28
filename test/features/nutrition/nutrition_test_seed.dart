import 'package:faderon/core/db/enums.dart';
import 'package:faderon/core/db/seed/food_seed.dart';

/// Testlerde kullanılan küçük hazır besin listesi.
const lentilSoupId = '00000000-0000-5000-8000-0000000000a1';
const chickenId = '00000000-0000-5000-8000-0000000000a2';
const riceId = '00000000-0000-5000-8000-0000000000a3';

FoodSeed testFoodSeed({int version = 1, String soupTr = 'Mercimek Çorbası'}) =>
    FoodSeed(
      version: version,
      units: const [
        SeedUnit(key: 'bowl', names: {'en': 'bowl', 'tr': 'kase'}),
        SeedUnit(
            key: 'ladle', names: {'en': 'ladle', 'tr': 'kepçe'}, ml: 125, regions: ['tr']),
        SeedUnit(
            key: 'cup', names: {'en': 'cup', 'tr': 'cup (240 ml)'}, ml: 240, regions: ['us']),
        SeedUnit(key: 'serving', names: {'en': 'serving', 'tr': 'porsiyon'}),
        SeedUnit(key: 'tbsp', names: {'en': 'tablespoon', 'tr': 'yemek kaşığı'}, ml: 15),
      ],
      foods: [
        SeedFood(
          id: lentilSoupId,
          kind: FoodKind.dish,
          group: 'dish',
          cuisine: 'turkish',
          kcal: 63,
          protein: 2.8,
          carbs: 9,
          fat: 1.9,
          names: {
            'en': (name: 'Red Lentil Soup', aliases: 'lentil soup'),
            'tr': (name: soupTr, aliases: 'süzme mercimek, Red Lentil Soup'),
          },
          portions: const [
            SeedPortion(unit: 'bowl', grams: 250, isDefault: true),
            SeedPortion(unit: 'cup', grams: 240, isDefault: false),
            SeedPortion(unit: 'ladle', grams: 125, isDefault: false),
          ],
        ),
        SeedFood(
          id: chickenId,
          kind: FoodKind.basic,
          group: 'poultry',
          cuisine: 'generic',
          kcal: 165,
          protein: 31,
          carbs: 0,
          fat: 3.6,
          names: {
            'en': (name: 'Chicken Breast (Cooked)', aliases: 'grilled chicken'),
            'tr': (name: 'Tavuk Göğsü (Pişmiş)', aliases: 'tavuk fileto, ızgara tavuk'),
          },
          portions: const [
            SeedPortion(unit: 'serving', grams: 120, isDefault: true),
          ],
        ),
        SeedFood(
          id: riceId,
          kind: FoodKind.basic,
          group: 'grain',
          cuisine: 'generic',
          kcal: 130,
          protein: 2.7,
          carbs: 28.2,
          fat: 0.3,
          names: {
            'en': (name: 'White Rice (Cooked)', aliases: null),
            'tr': (name: 'Beyaz Pirinç (Pişmiş)', aliases: 'pilav, pirinç'),
          },
          portions: const [
            SeedPortion(unit: 'serving', grams: 150, isDefault: true),
            SeedPortion(unit: 'tbsp', grams: 15, isDefault: false),
          ],
        ),
      ],
    );
