import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/data/habit_models.dart';
import '../../habits/data/habits_providers.dart';
import '../../habits/presentation/habit_format.dart';
import '../../nutrition/data/nutrition_providers.dart';
import '../../nutrition/data/nutrition_repository.dart';
import '../../settings/data/settings_providers.dart';
import '../../workout/data/workout_providers.dart';
import '../data/today_providers.dart';
import 'motivation_card_view.dart';

/// Bir kanalın bugünkü durumu (Bugün mikserindeki bir sürgü).
class TodayChannel {
  const TodayChannel({
    required this.channel,
    required this.name,
    required this.progress,
    required this.value,
    required this.route,
  });

  final KonsolChannel channel;
  final String name;

  /// 0..1 (hedef = 1).
  final double progress;

  /// Sürgünün altındaki kısa değer ("1.250", "2/4").
  final String value;
  final String route;
}

/// Master · Denge: kanalların ortalaması (0..1). Denge puanı formülü
/// Sonrası-1'de gelecek; şimdilik düz ortalama.
double todayBalance(Iterable<TodayChannel> channels) {
  final list = channels.toList();
  if (list.isEmpty) return 0;
  return list.fold(0.0, (s, c) => s + c.progress.clamp(0.0, 1.0)) /
      list.length;
}

/// Bugün sekmesi: LCD + zor gün, 4 kanal sürgüsü + Master denge, günün kartı.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  String? _flash;
  Timer? _flashTimer;

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _showFlash(String text) {
    _flashTimer?.cancel();
    setState(() => _flash = text);
    _flashTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  Future<void> _toggleEasy(String day) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(habitsRepositoryProvider);
    final result = await repo.toggleEasyDay(day);
    if (!mounted) return;
    switch (result) {
      case EasyDayToggle.limitReached:
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.easyDayLimit)));
      case EasyDayToggle.enabled:
        HapticFeedback.mediumImpact();
        final st = await repo.watchEasyDay(day).first;
        if (mounted) _showFlash(l10n.easyDayLeft(st.remaining));
      case EasyDayToggle.disabled:
        HapticFeedback.lightImpact();
    }
  }

  List<TodayChannel> _channels(String today, String code,
      AppLocalizations l10n) {
    final water = ref.watch(waterStatusProvider(today)).value;
    final habits =
        ref.watch(habitStatusesProvider(today)).value ?? const <HabitStatus>[];
    final sleep = ref.watch(sleepStatusProvider(today)).value;
    final nutrition = ref.watch(nutritionDayProvider(today, code)).value;
    final history = ref.watch(workoutHistoryProvider(code)).value ?? const [];
    final active = ref.watch(activeWorkoutProvider(code)).value;

    // CH1: bugün bitmiş antrenman → dolu; süren antrenman → yarım.
    final trained = history.any((w) => w.day == today);
    final training = active != null && active.day == today;
    final started = active != null && active.day == today && active.setCount > 0;
    final workout = trained ? 1.0 : (started ? 0.5 : 0.0);

    // CH2: kalori / hedef.
    final kcal = nutrition?.totals.kcal ?? 0;
    final kcalGoal =
        nutrition?.goals.kcal ?? NutritionRepository.defaultGoals.kcal;

    // CH4: alışkanlıklar + uyku hedefi.
    final sleepDone =
        sleep != null && sleep.week.isNotEmpty && sleep.week.last.done;
    final habitsDone = habits.where((h) => h.done).length + (sleepDone ? 1 : 0);
    final habitsTotal = habits.length + 1;

    return [
      TodayChannel(
        channel: KonsolChannel.workout,
        name: l10n.tabWorkout,
        progress: workout,
        value: trained
            ? l10n.todayWorkoutDone
            : training
                ? l10n.todayWorkoutActive
                : l10n.todayWorkoutNone,
        route: Routes.workout,
      ),
      TodayChannel(
        channel: KonsolChannel.nutrition,
        name: l10n.tabNutrition,
        progress: kcalGoal <= 0 ? 0 : kcal / kcalGoal,
        value: NumberFormat.decimalPattern(code).format(kcal.round()),
        route: Routes.nutrition,
      ),
      TodayChannel(
        channel: KonsolChannel.water,
        name: l10n.water,
        progress: water?.progress ?? 0,
        value: formatMl(water?.totalMl ?? 0, code),
        route: Routes.habits,
      ),
      TodayChannel(
        channel: KonsolChannel.habits,
        name: l10n.channelHabitsShort,
        progress: habitsDone / habitsTotal,
        value: '$habitsDone/$habitsTotal',
        route: Routes.habits,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final today = todayKey();

    final easy = ref.watch(easyDayStatusProvider(today)).value;
    final water = ref.watch(waterStatusProvider(today)).value;
    final card = ref.watch(todayMotivationProvider(today, code)).value;
    final units = ref.watch(unitSystemProvider);
    final channels = _channels(today, code, l10n);
    final balance = todayBalance(channels);
    final score = (balance * 100).round();

    // LCD: mesaj > zor gün; sonra günün kartı, su serisi, denge.
    final lcd = <String>[];
    if (_flash != null) {
      lcd.add(_flash!);
    } else if (easy?.isEasy ?? false) {
      lcd.add(l10n.easyDayOn((easy!.scale * 100).round()));
    }
    if (card != null) {
      final text = motivationText(card, l10n, units, code);
      if (text.isNotEmpty) lcd.add(text);
    }
    if (water != null && water.streak.current > 0) {
      lcd.add('${l10n.water} · ${l10n.streakDays(water.streak.current)}');
    }
    lcd.add('${l10n.todayBalance} $score');

    return TabPage(
      title: l10n.tabToday,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
            KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.xxl),
        children: [
          Row(
            children: [
              Expanded(
                child: LcdTicker(
                  height: 44,
                  leading: konsolUpper(
                      DateFormat.MMMd(code).format(parseDayKey(today)), locale),
                  text: konsolUpper(lcd.join(' · '), locale),
                ),
              ),
              const SizedBox(width: KonsolSpacing.s),
              KonsolKey(
                label: l10n.easyDay,
                selected: easy?.isEasy ?? false,
                showLed: true,
                ledColor: k.accent,
                height: 44,
                onPressed: easy == null ? null : () => _toggleEasy(today),
              ),
            ],
          ),
          const SizedBox(height: KonsolSpacing.m),
          KonsolPanel(
            title: l10n.todayMix,
            trailing: easy?.isEasy ?? false
                ? '${l10n.easyDay} · %${(easy!.scale * 100).round()}'
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    MasterMeter(
                      value: balance,
                      width: 112,
                      semanticLabel: l10n.todayBalance,
                      semanticValue: '$score / 100',
                    ),
                    const SizedBox(width: KonsolSpacing.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            konsolUpper('Master · ${l10n.todayBalance}', locale),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KonsolText.label.copyWith(color: k.inkMuted),
                          ),
                          Text('$score',
                              style:
                                  KonsolText.valueLarge.copyWith(color: k.ink)),
                          Text(
                            l10n.todayBalanceHint,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: k.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KonsolSpacing.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final c in channels)
                      Expanded(
                        child: _ChannelStrip(
                          channel: c,
                          onTap: () => context.go(c.route),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: KonsolSpacing.m),
          if (card != null)
            MotivationCardView(
              card: card,
              units: units,
              onToggleChallenge: card.type == MotivationCardType.challenge
                  ? () {
                      HapticFeedback.lightImpact();
                      ref
                          .read(motivationRepositoryProvider)
                          .toggleChallenge(today);
                    }
                  : null,
            ),
        ],
      ),
    );
  }
}

/// Bir kanal şeridi: kod, sürgü (gösterge), değer, ad. Dokununca kanalın
/// sekmesine gider.
class _ChannelStrip extends StatelessWidget {
  const _ChannelStrip({required this.channel, required this.onTap});

  final TodayChannel channel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final k = context.konsol;
    final color = k.channel(channel.channel);
    final label = KonsolText.label.copyWith(color: k.inkMuted);
    final reached = channel.progress >= 1 - 1e-9;

    return Semantics(
      button: true,
      label: l10n.todayOpenChannel(channel.name),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KonsolLed(on: reached, color: color),
                const SizedBox(width: 4),
                Text(channel.channel.code, style: label),
              ],
            ),
            const SizedBox(height: KonsolSpacing.xs),
            Fader(
              value: channel.progress,
              target: 1,
              color: color,
              height: 140,
            ),
            const SizedBox(height: KonsolSpacing.xs),
            Text(
              konsolUpper(channel.value, locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KonsolText.valueSmall.copyWith(color: k.ink),
            ),
            Text(
              konsolUpper(channel.name, locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: label,
            ),
          ],
        ),
      ),
    );
  }
}
