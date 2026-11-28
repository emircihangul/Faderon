import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../features/workout/data/session_models.dart';
import '../features/workout/data/workout_providers.dart';
import '../l10n/app_localizations.dart';

/// Alt menülü ana kabuk.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// Unutulan antrenman uygulama her açıldığında bir kez sorulur.
  static bool _staleChecked = false;

  @override
  void initState() {
    super.initState();
    if (!_staleChecked) {
      _staleChecked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkStaleWorkout());
    }
  }

  Future<void> _checkStaleWorkout() async {
    final repo = ref.read(workoutRepositoryProvider);
    StaleWorkout? found;
    try {
      found = await repo.staleWorkout();
    } catch (e) {
      debugPrint('Açık antrenman kontrolü başarısız: $e');
      return;
    }
    final stale = found;
    if (stale == null || !mounted) return;

    final l10n = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final start = '${DateFormat.MMMEd(tag).format(stale.startedAt)} '
        '${DateFormat.Hm(tag).format(stale.startedAt)}';
    final end = stale.lastSetAt;
    final body = end == null
        ? l10n.staleWorkoutEmptyBody(start)
        : l10n.staleWorkoutBody(start, DateFormat.Hm(tag).format(end));
    final action = end == null ? l10n.deleteWorkout : l10n.staleWorkoutFinish;

    final close = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.staleWorkoutTitle),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.staleWorkoutKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (close == true) await repo.closeStaleWorkout(stale);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Aynı sekmeye tekrar dokununca o sekmenin başına döner.
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.today_outlined),
              selectedIcon: const Icon(Icons.today),
              label: l10n.tabToday),
          NavigationDestination(
              icon: const Icon(Icons.fitness_center),
              label: l10n.tabWorkout),
          NavigationDestination(
              icon: const Icon(Icons.restaurant_outlined),
              selectedIcon: const Icon(Icons.restaurant),
              label: l10n.tabNutrition),
          NavigationDestination(
              icon: const Icon(Icons.monitor_weight_outlined),
              selectedIcon: const Icon(Icons.monitor_weight),
              label: l10n.tabBody),
          NavigationDestination(
              icon: const Icon(Icons.water_drop_outlined),
              selectedIcon: const Icon(Icons.water_drop),
              label: l10n.tabHabits),
        ],
      ),
    );
  }
}
