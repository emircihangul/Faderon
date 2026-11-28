import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:faderon/app/router.dart';
import 'package:faderon/app/theme.dart';
import 'package:faderon/core/db/app_database.dart';
import 'package:faderon/core/db/database_provider.dart';
import 'package:faderon/core/db/enums.dart';
import 'package:faderon/core/widgets/konsol/konsol_widgets.dart';
import 'package:faderon/features/onboarding/presentation/welcome_screen.dart';
import 'package:faderon/features/settings/data/settings_repository.dart';
import 'package:faderon/features/settings/presentation/profile_goals_screen.dart';
import 'package:faderon/features/settings/presentation/settings_screen.dart';
import 'package:faderon/l10n/app_localizations.dart';

/// Veritabanı işleri gerçek zamanda çalışsın diye kısa gerçek beklemeler.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump();
  }
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400); // 360 dp
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Widget _app(AppDatabase db, Widget home, {ThemeData? theme}) => ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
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

final _list = find.byType(Scrollable).first;

/// [key]'li bileşenin içindeki ikonlu tuş.
Finder _iconIn(String key, IconData icon) => find.descendant(
    of: find.byKey(Key(key)), matching: find.byIcon(icon));

void main() {
  for (final (name, theme) in [
    ('açık', AppTheme.light),
    ('koyu', AppTheme.dark),
  ]) {
    testWidgets('Ayarlar: Konsol paneli, özet, tema seçimi ($name, 360 dp)',
        (tester) async {
      _phone(tester);
      final db = AppDatabase(NativeDatabase.memory());
      final repo = SettingsRepository(db.settingsDao);
      await tester.runAsync(() async {
        await repo.saveProfile(displayName: 'Emir', heightCm: 180);
        await repo.setDailyGoals(
            waterMl: 3000, sleepMinutes: 450, targetWeightKg: 75);
      });

      await tester.pumpWidget(_app(db, const SettingsScreen(), theme: theme));
      await _settle(tester);

      expect(find.text('PROFİL VE HEDEFLER'), findsOneWidget);
      expect(find.text('Emir'), findsOneWidget);
      expect(find.text('180 cm'), findsOneWidget);
      expect(find.text('3.000 ml'), findsOneWidget);
      expect(find.text('75 kg'), findsOneWidget);
      expect(find.text('%50 · Ayda 4'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('KOYU'), 200, scrollable: _list);
      await tester.tap(find.text('KOYU'));
      await _settle(tester);
      final p = await tester.runAsync(() => repo.watchProfile().first);
      expect(p!.themePreference, ThemePreference.dark);

      await tester.scrollUntilVisible(find.text('LİSANSLAR'), 200, scrollable: _list);
      expect(find.text('LİSANSLAR'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _close(tester, db);
    });
  }

  testWidgets('Profil ve hedefler: su artır, hedef kilo, kaydet (360 dp)',
      (tester) async {
    _phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = SettingsRepository(db.settingsDao);

    await tester.pumpWidget(_app(db, const ProfileGoalsScreen()));
    await _settle(tester);

    expect(find.text('2.500 ml'), findsOneWidget);
    expect(find.text('8s 0dk'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Emir');
    await tester.enterText(find.byKey(const Key('profile-height')), '181');
    await tester.tap(_iconIn('goal-water', Icons.add));
    await tester.pump();
    await tester.tap(_iconIn('goal-sleep', Icons.remove));
    await tester.pump();
    expect(find.text('2.750 ml'), findsOneWidget);
    expect(find.text('7s 45dk'), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('goal-target-weight')), '74,5');

    await tester.scrollUntilVisible(find.text('%75'), 200, scrollable: _list);
    await tester.ensureVisible(find.text('%75'));
    await tester.pump();
    await tester.tap(find.text('%75'));
    await tester.pump();

    await tester.scrollUntilVisible(find.byKey(const Key('profile-save')), 200, scrollable: _list);
    await tester.tap(find.byKey(const Key('profile-save')));
    await _settle(tester);

    final (p, g) = (await tester.runAsync(() async =>
        (await repo.watchProfile().first, await repo.watchDailyGoals().first)))!;
    expect(p.displayName, 'Emir');
    expect(p.heightCm, 181);
    expect(p.easyDayScale, 0.75);
    expect(g.waterMl, 2750);
    expect(g.sleepMinutes, 465);
    expect(g.targetWeightKg, 74.5);
    expect(tester.takeException(), isNull);
    await _close(tester, db);
  });

  testWidgets('Profil ve hedefler: hatalı boy kaydedilmez', (tester) async {
    _phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = SettingsRepository(db.settingsDao);

    await tester.pumpWidget(_app(db, const ProfileGoalsScreen()));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('profile-height')), '30');
    await tester.scrollUntilVisible(find.byKey(const Key('profile-save')), 200, scrollable: _list);
    await tester.tap(find.byKey(const Key('profile-save')));
    await _settle(tester);

    expect(find.textContaining('hatalı görünüyor'), findsOneWidget);
    // Hatalı alanın altında geçerli aralık yazar (alan yukarıda kaldı).
    await tester.scrollUntilVisible(
        find.byKey(const Key('profile-height')), -200, scrollable: _list);
    await tester.pump();
    expect(find.text('100–250 cm arası'), findsOneWidget);
    final p = await tester.runAsync(() => repo.watchProfile().first);
    expect(p!.heightCm, isNull);
    await _close(tester, db);
  });

  testWidgets('İlk açılış: 3 adım, profil + hedefler + ilk kilo (360 dp)',
      (tester) async {
    _phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = SettingsRepository(db.settingsDao);

    final router = GoRouter(
      initialLocation: Routes.welcome,
      routes: [
        GoRoute(
            path: Routes.welcome,
            builder: (context, state) => const WelcomeScreen()),
        GoRoute(
            path: Routes.today,
            builder: (context, state) => const Text('BUGÜN-EKRANI')),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await _settle(tester);
    await tester.pump(const Duration(seconds: 2)); // kanal LED'leri

    expect(find.text('Sağlığını miksle.'), findsOneWidget);
    expect(find.text('ADIM 1/3'), findsOneWidget);
    expect(find.text('HAZIR'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('welcome-next')));
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('ADIM 2/3'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('profile-name')), 'Emir');
    await tester.enterText(
        find.byKey(const Key('profile-birth-year')), '2004');
    await tester.enterText(find.byKey(const Key('profile-height')), '180');
    await tester.enterText(
        find.byKey(const Key('profile-current-weight')), '80,5');

    await tester.tap(find.byKey(const Key('welcome-next')));
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('ADIM 3/3'), findsOneWidget);
    await tester.tap(_iconIn('goal-water', Icons.add));
    await tester.pump();
    await tester.enterText(
        find.byKey(const Key('goal-target-weight')), '75');
    expect(find.text('BAŞLA'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('welcome-next')));
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('BUGÜN-EKRANI'), findsOneWidget);
    final p = await tester.runAsync(() => repo.watchProfile().first);
    expect(p!.onboardingDone, isTrue);
    expect(p.displayName, 'Emir');
    expect(p.birthYear, 2004);
    expect(p.heightCm, 180);
    final g = await tester.runAsync(() => repo.watchDailyGoals().first);
    expect(g!.waterMl, 2750);
    expect(g.targetWeightKg, 75);
    final weights = await tester.runAsync(() => db.select(db.bodyMeasurements).get());
    expect(weights!.single.type, BodyMetric.weight);
    expect(weights.single.value, 80.5);
    await _close(tester, db);
  });

  testWidgets('İlk açılış: Atla → bir daha gösterilmez', (tester) async {
    _phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    final repo = SettingsRepository(db.settingsDao);
    final router = GoRouter(
      initialLocation: Routes.welcome,
      routes: [
        GoRoute(
            path: Routes.welcome,
            builder: (context, state) => const WelcomeScreen()),
        GoRoute(
            path: Routes.today,
            builder: (context, state) => const Text('BUGÜN-EKRANI')),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(
        theme: AppTheme.dark,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('welcome-skip')));
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('BUGÜN-EKRANI'), findsOneWidget);
    final p = await tester.runAsync(() => repo.watchProfile().first);
    expect(p!.onboardingDone, isTrue);
    expect(await tester.runAsync(() => db.select(db.goals).get()), isEmpty);
    await _close(tester, db);
  });

  testWidgets('Boş durum: sinyal yok + tuş', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: KonsolEmptyState(
          message: 'Henüz kayıt yok.',
          actionLabel: 'Ekle',
          onAction: () => tapped++,
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('SİNYAL YOK'), findsOneWidget);
    expect(find.text('Henüz kayıt yok.'), findsOneWidget);
    await tester.tap(find.text('EKLE'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tapped, 1);
  });
}
