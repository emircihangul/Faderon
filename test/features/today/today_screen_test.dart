import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/theme.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/database_provider.dart';
import 'package:gym_app/core/utils/dates.dart';
import 'package:gym_app/features/habits/data/habits_repository.dart';
import 'package:gym_app/features/today/data/motivation_repository.dart';
import 'package:gym_app/features/today/data/today_providers.dart';
import 'package:gym_app/features/today/presentation/today_screen.dart';
import 'package:gym_app/l10n/app_localizations.dart';

import 'motivation_repository_test.dart' show fileMotivationLoader;

/// Veritabanı işleri gerçek zamanda çalışsın diye kısa gerçek beklemeler.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump();
  }
}

Widget _app(AppDatabase db, {ThemeData? theme}) => ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        motivationRepositoryProvider.overrideWithValue(
            MotivationRepository(db, loadContent: fileMotivationLoader)),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TodayScreen(),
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
  testWidgets('Bugün: kanallar, denge, günün kartı, zor gün (360 dp)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final habits = HabitsRepository(db.habitsDao);
    await tester.runAsync(() => habits.addWater(2500));

    await tester.pumpWidget(_app(db));
    await _settle(tester);

    for (final ch in ['CH1', 'CH2', 'CH3', 'CH4']) {
      expect(find.text(ch), findsOneWidget);
    }
    expect(find.text('2.500'), findsOneWidget); // su kanalı
    expect(find.text('1/1'), findsNothing); // uyku kaydı yok → 0/1
    expect(find.text('0/1'), findsOneWidget);
    // Denge: su dolu, diğerleri boş → 25.
    expect(find.text('25'), findsOneWidget);
    expect(find.text('GÜNÜN KARTI'), findsOneWidget);
    expect(await tester.runAsync(
            () => db.motivationDao.motivationOn(todayKey())),
        isNotNull);

    await tester.tap(find.text('ZOR GÜN'));
    await _settle(tester);
    final easy =
        await tester.runAsync(() => habits.watchEasyDay(todayKey()).first);
    expect(easy!.isEasy, isTrue);
    expect(find.text('ZOR GÜN · %50'), findsOneWidget);

    await _close(tester, db);
  });

  testWidgets('Bugün koyu temada da açılıyor', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(_app(db, theme: AppTheme.dark));
    await _settle(tester);
    expect(find.text('GÜNÜN KARTI'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    await _close(tester, db);
  });
}
