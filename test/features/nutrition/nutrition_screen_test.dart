import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/theme.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/database_provider.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/db/seed/food_seed.dart';
import 'package:gym_app/core/utils/dates.dart';
import 'package:gym_app/core/widgets/konsol/konsol_widgets.dart';
import 'package:gym_app/features/nutrition/data/nutrition_repository.dart';
import 'package:gym_app/features/nutrition/presentation/add_food_screen.dart';
import 'package:gym_app/features/nutrition/presentation/nutrition_screen.dart';
import 'package:gym_app/l10n/app_localizations.dart';

import 'nutrition_test_seed.dart';

/// Veritabanı işleri gerçek zamanda çalışsın diye kısa gerçek beklemeler.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    // Alt sayfa (bottom sheet) animasyonları da ilerlesin.
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Widget _app(AppDatabase db, Widget home) => ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
  await _settle(tester);
  await tester.runAsync(() =>
      db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

void _bigScreen(WidgetTester tester) {
  // 360 dp genişlik (dar ekran taşmalarını yakalasın), uzun ekran.
  tester.view.physicalSize = const Size(1080, 5400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('beslenme: kayıtlar, pad ile ekle, geri al, hedefler',
      (tester) async {
    _bigScreen(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = NutritionRepository(db.nutritionDao);
    await tester.runAsync(() async {
      await seedFoods(db, testFoodSeed());
      final foods = await repo.watchFoods('tr', 'tr').first;
      final soup = foods.firstWhere((f) => f.id == lentilSoupId);
      await repo.addEntry(
          food: soup, meal: MealType.lunch, portion: soup.defaultPortion);
    });

    await tester.pumpWidget(_app(db, const NutritionScreen()));
    await _settle(tester);

    // Pad + kayıt satırı
    expect(find.text('Mercimek Çorbası'), findsNWidgets(2));
    expect(find.text('1 kase · 250 g'), findsOneWidget);
    expect(find.text('HEDEF 2.000 KCAL'), findsOneWidget);
    expect(find.byType(Fader), findsNWidgets(3));

    // Pad'e dokun → aynı porsiyon tekrar eklenir.
    await tester.tap(find.byType(Pad).first);
    await _settle(tester);
    var day = await tester.runAsync(() => repo.watchDay(todayKey(), 'tr').first);
    expect(day!.entries, hasLength(2));
    expect(day.totals.kcal, closeTo(63 * 5, 1e-9));

    // Geri al
    await tester.tap(find.bySemanticsLabel('Son kaydı geri al'));
    await _settle(tester);
    day = await tester.runAsync(() => repo.watchDay(todayKey(), 'tr').first);
    expect(day!.entries, hasLength(1));

    // Hedefler
    await tester.tap(find.text('HEDEFLER'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '2400');
    await tester.enterText(find.byType(TextField).at(1), '150');
    await tester.tap(find.text('KAYDET'));
    await _settle(tester);
    day = await tester.runAsync(() => repo.watchDay(todayKey(), 'tr').first);
    expect(day!.goals.kcal, 2400);
    expect(day.goals.protein, 150);
    expect(find.text('HEDEF 2.400 KCAL'), findsOneWidget);

    await _close(tester, db);
  });

  testWidgets('besin ekle: ara, porsiyon seç, miktar artır, ekle',
      (tester) async {
    _bigScreen(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = NutritionRepository(db.nutritionDao);
    await tester.runAsync(() => seedFoods(db, testFoodSeed()));

    await tester.pumpWidget(
        _app(db, const AddFoodScreen(meal: MealType.dinner)));
    await _settle(tester);

    await tester.enterText(find.byType(TextField), 'tavuk');
    await _settle(tester);
    expect(find.text('Mercimek Çorbası'), findsNothing);
    await tester.tap(find.text('Tavuk Göğsü (Pişmiş)'));
    await _settle(tester);

    // Varsayılan: 1 porsiyon (120 g) → + ile 1,5
    expect(find.text('198'), findsOneWidget); // 165 × 1,2
    await tester.tap(find.bySemanticsLabel('Artır'));
    await tester.pump();
    expect(find.text('297'), findsOneWidget);
    await tester.tap(find.textContaining('EKLE ·'));
    await _settle(tester);

    final day = await tester.runAsync(() => repo.watchDay(todayKey(), 'tr').first);
    expect(day!.entries, hasLength(1));
    final e = day.entries.single;
    expect(e.meal, MealType.dinner);
    expect(e.grams, 180);
    expect(e.portionCount, 1.5);
    expect(find.text('Eklendi: Tavuk Göğsü (Pişmiş)'), findsOneWidget);

    await _close(tester, db);
  });

  testWidgets('besin ekle: kendi besinini oluştur ve ekle', (tester) async {
    _bigScreen(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = NutritionRepository(db.nutritionDao);
    await tester.runAsync(() => seedFoods(db, testFoodSeed()));

    await tester.pumpWidget(
        _app(db, const AddFoodScreen(meal: MealType.snack)));
    await _settle(tester);

    await tester.enterText(find.byType(TextField), 'Protein bar');
    await _settle(tester);
    expect(find.text('BESİN BULUNAMADI'), findsOneWidget); // boş durum etiketi
    await tester.tap(find.text('KENDİ BESİNİNİ EKLE'));
    await _settle(tester);

    // Ad arama metninden geldi; kcal, P, K, Y, porsiyon
    final fields = find.descendant(
        of: find.byType(BottomSheet), matching: find.byType(TextField));
    expect(fields, findsNWidgets(6));
    await tester.enterText(fields.at(1), '380');
    await tester.enterText(fields.at(2), '30');
    await tester.enterText(fields.at(3), '40');
    await tester.enterText(fields.at(4), '12');
    await tester.enterText(fields.at(5), '50');
    await tester.tap(find.text('KAYDET'));
    await _settle(tester);

    // Porsiyon formu açıldı: 1 porsiyon = 50 g → 190 kcal
    expect(find.text('190'), findsOneWidget);
    await tester.tap(find.textContaining('EKLE ·'));
    await _settle(tester);

    final day = await tester.runAsync(() => repo.watchDay(todayKey(), 'tr').first);
    expect(day!.entries.single.foodName, 'Protein bar');
    expect(day.entries.single.macros.kcal, closeTo(190, 1e-9));

    await _close(tester, db);
  });
}
