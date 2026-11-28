import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/app/theme.dart';
import 'package:faderon/core/db/app_database.dart';
import 'package:faderon/core/db/database_provider.dart';
import 'package:faderon/core/db/enums.dart';
import 'package:faderon/features/body/data/body_repository.dart';
import 'package:faderon/features/body/presentation/body_screen.dart';
import 'package:faderon/l10n/app_localizations.dart';

/// Veritabanı işleri gerçek zamanda çalışsın diye kısa gerçek beklemeler.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  testWidgets('vücut ekranı: ölçü seç, düğmeyle ayarla, kaydet, geri al',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final repo = BodyRepository(db.bodyDao);
    await tester.runAsync(() async {
      await repo.addMeasurement(BodyMetric.weight, 83.0,
          at: DateTime.now().subtract(const Duration(days: 3)));
      await repo.addMeasurement(BodyMetric.weight, 82.4);
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BodyScreen(),
      ),
    ));
    await _settle(tester);

    // Ölçü tuşları ve son kayıt + fark.
    expect(find.text('KİLO'), findsOneWidget);
    expect(find.text('BOYUN'), findsOneWidget);
    expect(find.text('YAĞ %'), findsOneWidget);
    expect(find.text('KAYITLI'), findsOneWidget);

    // +0,1 → fark görünür, kaydet.
    await tester.tap(find.text('+0,1'));
    await tester.pump();
    expect(find.text('FARK +0,1'), findsOneWidget);
    await tester.tap(find.text('KAYDET · 82,5 KG'));
    await _settle(tester);

    var latest = await tester.runAsync(() => repo.watchHistory(BodyMetric.weight).first);
    expect(latest!.last.value, 82.5);
    expect(find.text('KAYITLI'), findsOneWidget);

    // İkinci kayıt: 82,6.
    await tester.tap(find.text('+0,1'));
    await tester.pump();
    await tester.tap(find.text('KAYDET · 82,6 KG'));
    await _settle(tester);

    // Geri al (1): 82,6 silinir, düğme 82,5'e döner.
    await tester.tap(find.text('GERİ AL'));
    await _settle(tester);
    latest = await tester.runAsync(() => repo.watchHistory(BodyMetric.weight).first);
    expect(latest!.last.value, 82.5);
    expect(find.text('KAYITLI'), findsOneWidget);
    expect(find.text('KAYDET · 82,5 KG'), findsOneWidget);

    // Geri al (2): 82,5 de silinir, düğme 82,4'e döner, tuş kaybolur.
    await tester.tap(find.text('GERİ AL'));
    await _settle(tester);
    latest = await tester.runAsync(() => repo.watchHistory(BodyMetric.weight).first);
    expect(latest!.last.value, 82.4);
    expect(find.text('KAYITLI'), findsOneWidget);
    expect(find.text('KAYDET · 82,4 KG'), findsOneWidget);
    expect(find.text('GERİ AL'), findsNothing);

    // Başka ölçüye geç: kayıt yok → ilk kayıt.
    await tester.tap(find.text('BEL'));
    await tester.pump();
    expect(find.text('İLK KAYIT'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await _settle(tester);
    await tester.runAsync(() => db
        .close()
        .timeout(const Duration(seconds: 2), onTimeout: () {}));
  });
}
