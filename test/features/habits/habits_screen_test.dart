import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/theme.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/database_provider.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/utils/dates.dart';
import 'package:gym_app/features/habits/data/habits_repository.dart';
import 'package:gym_app/features/habits/presentation/habits_screen.dart';
import 'package:gym_app/features/habits/presentation/sleep_screen.dart';
import 'package:gym_app/l10n/app_localizations.dart';

/// Veritabanı işleri gerçek zamanda çalışsın diye kısa gerçek beklemeler.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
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

void main() {

  testWidgets('alışkanlıklar: su ekle, yap, sayısal artır, zor gün',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final repo = HabitsRepository(db.habitsDao);
    await tester.runAsync(() async {
      await repo.addHabit(name: 'Vitamin', kind: HabitKind.boolean);
      await repo.addHabit(
          name: 'Kitap',
          kind: HabitKind.count,
          target: 20,
          unit: 'sayfa',
          step: 5);
    });

    await tester.pumpWidget(_app(db, const HabitsScreen()));
    await _settle(tester);

    expect(find.text('Vitamin'), findsOneWidget);
    expect(find.text('0/20'), findsOneWidget);
    expect(find.text('HEDEF 2.500 ML'), findsOneWidget);

    // Su: +330 iki kez, sonra geri al.
    final add330 = find.bySemanticsLabel('330 ml ekle');
    await tester.tap(add330);
    await _settle(tester);
    await tester.tap(add330);
    await _settle(tester);
    var water = await tester.runAsync(() => repo.watchWater(todayKey()).first);
    expect(water!.totalMl, 660);
    expect(find.text('660'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Son su kaydını geri al'));
    await _settle(tester);
    water = await tester.runAsync(() => repo.watchWater(todayKey()).first);
    expect(water!.totalMl, 330);

    // Evet/hayır alışkanlığı.
    await tester.tap(find.text('YAP'));
    await _settle(tester);
    expect(find.text('YAPILDI'), findsOneWidget);
    expect(find.text('SERİ 1'), findsOneWidget);

    // Sayısal: +5 iki kez → 10/20.
    await tester.tap(find.text('+'));
    await _settle(tester);
    await tester.tap(find.text('+'));
    await _settle(tester);
    expect(find.text('10/20'), findsOneWidget);

    // Zor gün: hedefler yarıya.
    await tester.tap(find.text('ZOR GÜN'));
    await _settle(tester);
    expect(find.text('HEDEF 1.250 ML'), findsOneWidget);
    expect(find.text('10/10'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _close(tester, db);
  });

  testWidgets('uyku: +15 dk, kaydet, sil', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final repo = HabitsRepository(db.habitsDao);

    await tester.pumpWidget(_app(db, const SleepScreen()));
    await _settle(tester);

    // Varsayılan 23:00 → 07:00; yatış seçili, +15 → 23:15.
    expect(find.text('23:00'), findsOneWidget);
    await tester.tap(find.text('+15'));
    await tester.pump();
    expect(find.text('23:15'), findsOneWidget);
    expect(find.text('7S 45DK'), findsOneWidget);

    // Kalite 4, kaydet.
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('KAYDET · 7S 45DK'));
    await _settle(tester);

    var s = await tester.runAsync(() => repo.watchSleep(todayKey()).first);
    expect(s!.entry!.minutes, 465);
    expect(s.entry!.quality, 4);

    await tester.tap(find.text('KAYDI SİL'));
    await _settle(tester);
    s = await tester.runAsync(() => repo.watchSleep(todayKey()).first);
    expect(s!.entry, isNull);
    expect(tester.takeException(), isNull);

    await _close(tester, db);
  });
}
