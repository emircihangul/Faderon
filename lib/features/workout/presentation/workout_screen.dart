import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/widgets/every_second.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';
import '../data/session_models.dart';
import '../data/workout_providers.dart';
import 'workout_format.dart';

/// Antrenman sekmesi: başlat / devam et, kütüphane, geçmiş.
class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    await ref.read(workoutRepositoryProvider).startWorkout();
    if (context.mounted) context.push(Routes.workoutSession);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final active = ref.watch(activeWorkoutProvider(code));
    final history = ref.watch(workoutHistoryProvider(code));

    return TabPage(
      title: l10n.tabWorkout,
      body: ListView(
        padding: const EdgeInsets.all(KonsolSpacing.screen),
        children: [
          active.when(
            loading: () => const SizedBox(height: 48),
            error: (e, _) => Text('$e'),
            data: (a) => a == null
                ? KonsolKey(
                    label: l10n.startWorkout,
                    style: KonsolKeyStyle.accent,
                    expand: true,
                    height: 48,
                    onPressed: () => _start(context, ref),
                  )
                : Column(
                    children: [
                      EverySecond(
                        builder: (context, now) => LcdTicker(
                          leading: KonsolChannel.workout.code,
                          text: konsolUpper(
                            '${l10n.workoutInProgress} · ${l10n.exercisesCount(a.exercises.length)}',
                            locale,
                          ),
                          trailing: formatClock(a.duration(now)),
                        ),
                      ),
                      const SizedBox(height: KonsolSpacing.s),
                      KonsolKey(
                        label: l10n.continueWorkout,
                        style: KonsolKeyStyle.accent,
                        expand: true,
                        height: 48,
                        onPressed: () => context.push(Routes.workoutSession),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: KonsolSpacing.m),
          KonsolKey(
            icon: Icons.list_alt,
            label: l10n.exerciseLibrary,
            expand: true,
            onPressed: () => context.go(Routes.exerciseLibrary),
          ),
          const SizedBox(height: KonsolSpacing.xl),
          Text(
            konsolUpper(l10n.history, locale),
            style: KonsolText.label.copyWith(color: k.inkMuted),
          ),
          const SizedBox(height: KonsolSpacing.s),
          history.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(KonsolSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('$e'),
            data: (list) => list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: KonsolSpacing.xl),
                    child: Text(
                      l10n.noWorkoutsYet,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: k.inkMuted),
                    ),
                  )
                : Column(
                    children: [
                      for (final w in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: KonsolSpacing.s),
                          child: WorkoutHistoryTile(
                            workout: w,
                            onTap: () =>
                                context.push(Routes.workoutDetail(w.id)),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Geçmiş listesindeki bir antrenman: tarih, egzersizler, süre, set sayısı.
class WorkoutHistoryTile extends StatelessWidget {
  const WorkoutHistoryTile({super.key, required this.workout, this.onTap});

  final WorkoutSession workout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final k = context.konsol;
    final w = workout;

    final names = w.exercises.map((e) => e.name).toList();
    final shown = names.take(3).join(', ');
    final more = names.length > 3 ? ' +${names.length - 3}' : '';

    return Material(
      color: k.panel,
      shape: RoundedRectangleBorder(
        borderRadius: KonsolRadii.channelCardBr,
        side: BorderSide(color: k.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(KonsolSpacing.m),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.MMMEd(locale.toLanguageTag()).format(w.startedAt),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (shown.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '$shown$more',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: k.inkMuted, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: KonsolSpacing.m),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatClock(w.duration()),
                    style: KonsolText.valueSmall.copyWith(color: k.ink),
                  ),
                  Text(
                    konsolUpper(l10n.setsCount(w.setCount), locale),
                    style: KonsolText.label.copyWith(color: k.inkMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
