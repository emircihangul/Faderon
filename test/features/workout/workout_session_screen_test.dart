import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/theme.dart';
import 'package:gym_app/core/db/app_database.dart';
import 'package:gym_app/core/db/database_provider.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/features/workout/data/workout_repository.dart';
import 'package:gym_app/features/workout/presentation/workout_session_screen.dart';
import 'package:gym_app/l10n/app_localizations.dart';

/// Veritabanı işleri gerçek zamanda çalışsın diye kısa gerçek beklemeler.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  testWidgets('oturum ekranı: egzersiz görünür, "Seti kaydet" set ekler',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    final repo = WorkoutRepository(db.workoutDao);
    late String workoutId;
    await tester.runAsync(() async {
      final bench = await repo.addCustomExercise(
        name: 'Bench press',
        muscle: MuscleGroup.chest,
        equipment: Equipment.barbell,
        tracking: ExerciseTracking.weightReps,
      );
      workoutId = await repo.startWorkout();
      await repo.addExercise(workoutId, bench);
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const WorkoutSessionScreen(),
      ),
    ));
    await _settle(tester);

    expect(find.text('Bench press'), findsWidgets);
    expect(find.text('İLK KEZ'), findsOneWidget);

    await tester.tap(find.text('SETİ KAYDET'));
    await _settle(tester);

    final session = await tester.runAsync(
        () => repo.watchWorkout(workoutId, 'tr').first);
    expect(session!.setCount, 1);
    expect(session.exercises.single.sets.single.weightKg, 20);
    expect(session.exercises.single.sets.single.reps, 8);
    expect(tester.takeException(), isNull);

    // Zamanlayıcılar ve akışlar kapansın diye ağacı kaldır, yarım kalan
    // veritabanı işlerinin bitmesini bekle, sonra kapat (takılırsa bekleme).
    await tester.pumpWidget(const SizedBox());
    // drift, kapanan sorgu akışları için 0 sn'lik bir zamanlayıcı kurar.
    await tester.pump(const Duration(seconds: 1));
    await _settle(tester);
    await tester.runAsync(() => db
        .close()
        .timeout(const Duration(seconds: 2), onTimeout: () {}));
  });
}
