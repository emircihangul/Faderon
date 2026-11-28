import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/widgets/konsol/konsol_gallery_screen.dart';
import '../features/body/presentation/body_screen.dart';
import '../features/habits/presentation/habits_screen.dart';
import '../features/habits/presentation/sleep_screen.dart';
import '../core/db/enums.dart';
import '../features/nutrition/data/nutrition_models.dart';
import '../features/nutrition/presentation/add_food_screen.dart';
import '../features/nutrition/presentation/nutrition_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/settings/data/settings_providers.dart';
import '../features/settings/presentation/profile_goals_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/workout/presentation/exercise_library_screen.dart';
import '../features/workout/presentation/workout_detail_screen.dart';
import '../features/workout/presentation/workout_screen.dart';
import '../features/workout/presentation/workout_session_screen.dart';
import 'app_shell.dart';

part 'router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class Routes {
  static const today = '/today';
  static const workout = '/workout';
  static const exerciseLibrary = '/workout/exercises';
  static String workoutDetail(String id) => '/workout/history/$id';

  /// Devam eden antrenman (tam ekran, alt menü yok).
  static const workoutSession = '/session';

  /// Antrenmana egzersiz seçme (kütüphane, seçim modu). Seçilen id ile döner.
  static const pickExercise = '/pick-exercise';
  static const nutrition = '/nutrition';

  /// Besin arama + ekleme (tam ekran). ?meal=lunch
  static const addFood = '/add-food';
  static String addFoodFor(MealType meal) => '$addFood?meal=${meal.name}';
  static const body = '/body';
  static const habits = '/habits';

  /// Uyku kaydı (Alışkanlıklar sekmesinin içinde).
  static const sleep = '/habits/sleep';
  static const settings = '/settings';

  /// Ayarlar → Profil ve hedefler.
  static const profileGoals = '/settings/profile';

  /// İlk açılış (karşılama) ekranı. Tam ekran, alt menü yok.
  static const welcome = '/welcome';

  /// Geliştirici: Konsol bileşen galerisi (sadece debug).
  static const konsolGallery = '/dev/konsol';
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // main.dart profili açılıştan önce yükler. Karşılama tamamlanmadıysa
  // uygulama oradan başlar (sadece okunur: router yeniden kurulmasın).
  final profile = ref.read(profileProvider).value;
  final start = profile != null && !profile.onboardingDone
      ? Routes.welcome
      : Routes.today;
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: start,
    routes: [
      // 5 sekme; her sekme kendi gezinme geçmişini korur.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          _branch(Routes.today, const TodayScreen()),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.workout,
              builder: (context, state) => const WorkoutScreen(),
              routes: [
                // Alt menü görünür kalsın diye sekmenin içinde.
                GoRoute(
                  path: 'exercises',
                  builder: (context, state) => const ExerciseLibraryScreen(),
                ),
                GoRoute(
                  path: 'history/:id',
                  builder: (context, state) => WorkoutDetailScreen(
                    workoutId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ]),
          _branch(Routes.nutrition, const NutritionScreen()),
          _branch(Routes.body, const BodyScreen()),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.habits,
              builder: (context, state) => const HabitsScreen(),
              routes: [
                GoRoute(
                  path: 'sleep',
                  builder: (context, state) => const SleepScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),
      // Ayarlar alt menünün üstünde, tam ekran açılır.
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'profile',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const ProfileGoalsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: Routes.welcome,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.workoutSession,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const WorkoutSessionScreen(),
      ),
      GoRoute(
        path: Routes.pickExercise,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ExerciseLibraryScreen(pickMode: true),
      ),
      GoRoute(
        path: Routes.addFood,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => AddFoodScreen(
          meal: MealType.values
                  .asNameMap()[state.uri.queryParameters['meal']] ??
              mealForHour(DateTime.now().hour),
        ),
      ),
      GoRoute(
        path: Routes.konsolGallery,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const KonsolGalleryScreen(),
      ),
    ],
  );
}

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen)],
    );
