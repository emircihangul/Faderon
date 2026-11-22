import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../data/session_models.dart';
import '../data/workout_providers.dart';
import 'workout_format.dart';

/// Geçmişteki bir antrenmanın özeti: süre, set, hacim ve egzersiz egzersiz setler.
class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({super.key, required this.workoutId});

  final String workoutId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteWorkoutQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(workoutRepositoryProvider).deleteWorkout(workoutId);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final workout = ref.watch(workoutDetailProvider(workoutId, code));
    final units = ref.watch(unitSystemProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.value == null
            ? l10n.history
            : DateFormat.yMMMEd(code).format(workout.value!.startedAt)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.deleteWorkout,
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: workout.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (w) => w == null
            ? const SizedBox.shrink()
            : _Body(workout: w, units: units),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.workout, required this.units});

  final WorkoutSession workout;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final w = workout;
    final label = KonsolText.label.copyWith(color: k.inkMuted);

    Widget stat(String name, String value) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(KonsolSpacing.m),
            decoration: BoxDecoration(
              color: k.panel,
              borderRadius: KonsolRadii.channelCardBr,
              border: Border.all(color: k.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(konsolUpper(name, locale), style: label),
                const SizedBox(height: 4),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KonsolText.valueMedium.copyWith(color: k.ink)),
              ],
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(KonsolSpacing.screen),
      children: [
        Row(
          children: [
            stat(l10n.duration, formatClock(w.duration())),
            const SizedBox(width: KonsolSpacing.s),
            stat('SET', '${w.setCount}'),
            const SizedBox(width: KonsolSpacing.s),
            stat(l10n.volume, formatWeight(w.volumeKg, units, code)),
          ],
        ),
        const SizedBox(height: KonsolSpacing.l),
        for (final e in w.exercises)
          Padding(
            padding: const EdgeInsets.only(bottom: KonsolSpacing.s),
            child: Container(
              padding: const EdgeInsets.all(KonsolSpacing.m),
              decoration: BoxDecoration(
                color: k.panel,
                borderRadius: KonsolRadii.channelCardBr,
                border: Border.all(color: k.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: KonsolSpacing.xs),
                  for (final (i, s) in e.sets.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text('${i + 1}', style: label),
                          ),
                          Text(
                            formatSetLong(
                                s, e.tracking, units, code, l10n.repsWord),
                            style: KonsolText.valueSmall.copyWith(color: k.ink),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
