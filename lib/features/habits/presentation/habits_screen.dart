import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';
import '../data/habit_models.dart';
import '../data/habits_providers.dart';
import 'add_habit_sheet.dart';
import 'habit_format.dart';

/// Alışkanlıklar sekmesi: su (CH3), zor gün, alışkanlıklar (CH4), uyku özeti.
class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  /// Hızlı su tuşları (ml).
  static const waterAmounts = [200, 330, 500];

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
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

  Future<void> _confirmRemove(HabitItem habit) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeHabit),
        content: Text(l10n.removeHabitQuestion(habit.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(habitsRepositoryProvider).archiveHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final today = todayKey();

    final water = ref.watch(waterStatusProvider(today)).value;
    final habits =
        ref.watch(habitStatusesProvider(today)).value ?? const <HabitStatus>[];
    final sleep = ref.watch(sleepStatusProvider(today)).value;
    final easy = ref.watch(easyDayStatusProvider(today)).value;

    // LCD: mesaj > zor gün > su durumu.
    final lcd = <String>[];
    if (_flash != null) {
      lcd.add(_flash!);
    } else if (easy?.isEasy ?? false) {
      lcd.add(l10n.easyDayOn((easy!.scale * 100).round()));
    }
    if (water != null) {
      lcd.add('${l10n.water} ${formatMl(water.totalMl, code)} / '
          '${formatMl(water.goalMl, code)} ml');
      lcd.add(water.reached
          ? l10n.waterReached
          : l10n.waterLeft(formatMl(water.goalMl - water.totalMl, code)));
      if (water.streak.current > 0) {
        lcd.add(l10n.streakDays(water.streak.current));
      }
    }

    return TabPage(
      title: l10n.tabHabits,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
            KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.xxl),
        children: [
          Row(
            children: [
              Expanded(
                child: LcdTicker(
                  height: 44,
                  leading: KonsolChannel.water.code,
                  text: konsolUpper(lcd.join(' · '), locale),
                  trailing: water == null
                      ? null
                      : '%${(water.progress * 100).round()}',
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
          if (water != null) _waterPanel(water, l10n, code),
          const SizedBox(height: KonsolSpacing.m),
          KonsolPanel(
            title: '${KonsolChannel.habits.code} · ${l10n.habits}'
                '${habits.isEmpty ? '' : ' · ${habits.where((h) => h.done).length}/${habits.length}'}',
            trailing: habits.isEmpty ? null : l10n.habitsLast7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (habits.isEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: KonsolSpacing.m),
                    child: Text(l10n.habitsEmpty,
                        style: TextStyle(color: k.inkMuted)),
                  ),
                for (final h in habits)
                  _HabitRow(
                    status: h,
                    onToggle: () => ref
                        .read(habitsRepositoryProvider)
                        .toggleHabit(h.habit.id, today),
                    onStep: (up) => ref
                        .read(habitsRepositoryProvider)
                        .stepHabit(h.habit.id, today, up: up),
                    onLongPress: () => _confirmRemove(h.habit),
                  ),
                const SizedBox(height: KonsolSpacing.m),
                KonsolKey(
                  icon: Icons.add,
                  label: l10n.addHabit,
                  expand: true,
                  onPressed: () => showAddHabitSheet(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: KonsolSpacing.m),
          if (sleep != null) _SleepCard(status: sleep),
        ],
      ),
    );
  }

  Widget _waterPanel(WaterStatus water, AppLocalizations l10n, String code) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final repo = ref.read(habitsRepositoryProvider);
    final last = water.entries.isEmpty ? null : water.entries.last.amountMl;
    final names = [l10n.waterGlass, l10n.waterCan, l10n.waterBottle];

    Widget key(Widget top, String sub, String semantic, VoidCallback? onTap) =>
        Expanded(
          child: KonsolKey(
            expand: true,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            semanticLabel: semantic,
            onPressed: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                top,
                Text(
                  konsolUpper(sub, locale),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );

    return KonsolPanel(
      title: '${KonsolChannel.water.code} · ${l10n.water}',
      trailing: l10n.waterGoal(formatMl(water.goalMl, code)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(formatMl(water.totalMl, code),
                  style: KonsolText.valueLarge.copyWith(color: k.ink)),
              const SizedBox(width: KonsolSpacing.s),
              Text('/ ${formatMl(water.goalMl, code)} ML',
                  style: KonsolText.label.copyWith(color: k.inkMuted)),
              const Spacer(),
              if (last != null)
                Text('+$last',
                    style: KonsolText.label.copyWith(color: k.inkMuted)),
            ],
          ),
          const SizedBox(height: KonsolSpacing.s),
          LedLadder(
            value: water.progress,
            count: 12,
            axis: Axis.horizontal,
            thickness: 16,
            gap: 4,
            color: k.water,
            pulseLast: !water.reached,
            semanticLabel: '${l10n.water} '
                '${formatMl(water.totalMl, code)} / ${formatMl(water.goalMl, code)} ml',
          ),
          const SizedBox(height: KonsolSpacing.m),
          Row(
            children: [
              for (var i = 0; i < HabitsScreen.waterAmounts.length; i++) ...[
                key(
                  Text('+${HabitsScreen.waterAmounts[i]}',
                      style: KonsolText.valueSmall.copyWith(color: k.ink)),
                  names[i],
                  l10n.addWaterAmount('${HabitsScreen.waterAmounts[i]}'),
                  () {
                    HapticFeedback.lightImpact();
                    repo.addWater(HabitsScreen.waterAmounts[i]);
                  },
                ),
                const SizedBox(width: KonsolSpacing.s),
              ],
              key(
                const Icon(Icons.undo, size: 16),
                l10n.undo,
                l10n.undoWater,
                water.entries.isEmpty
                    ? null
                    : () => repo.undoLastWater(water.day),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Alışkanlık satırı: ad + son 7 gün LED'leri + seri; sağda yap/yapıldı
/// tuşu ya da sayısal − değer/hedef +. Uzun basınca kaldırma sorulur.
class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.status,
    required this.onToggle,
    required this.onStep,
    required this.onLongPress,
  });

  final HabitStatus status;
  final VoidCallback onToggle;
  final ValueChanged<bool> onStep;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final h = status.habit;
    final isCount = h.kind == HabitKind.count;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: KonsolSpacing.s),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: k.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, color: k.ink),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      for (final d in status.week) ...[
                        AnimatedContainer(
                          duration: KonsolMotion.fillColor,
                          width: 14,
                          height: 6,
                          decoration: BoxDecoration(
                            color: d.done ? k.habits : k.ledOff,
                            borderRadius:
                                const BorderRadius.all(Radius.circular(2)),
                          ),
                        ),
                        const SizedBox(width: 3),
                      ],
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          konsolUpper(
                              l10n.streakShort(status.streak.current), locale),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KonsolText.label.copyWith(color: k.inkMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: KonsolSpacing.s),
            if (isCount) ...[
              KonsolKey(
                label: '−',
                minWidth: 40,
                padding: EdgeInsets.zero,
                semanticLabel:
                    '${h.name} −${formatHabitValue(h.step, code)}',
                onPressed: status.value > 0 ? () => onStep(false) : null,
              ),
              SizedBox(
                width: 64,
                child: Column(
                  children: [
                    Text(
                      '${formatHabitValue(status.value, code)}/'
                      '${formatHabitValue(status.target, code)}',
                      maxLines: 1,
                      style: KonsolText.valueSmall.copyWith(color: k.ink),
                    ),
                    if (h.unit != null)
                      Text(
                        konsolUpper(h.unit!, locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KonsolText.label.copyWith(color: k.inkMuted),
                      ),
                  ],
                ),
              ),
              KonsolKey(
                label: '+',
                minWidth: 40,
                padding: EdgeInsets.zero,
                selected: status.done,
                semanticLabel:
                    '${h.name} +${formatHabitValue(h.step, code)}',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onStep(true);
                },
              ),
            ] else
              KonsolKey(
                label: status.done ? l10n.habitDone : l10n.habitDo,
                selected: status.done,
                showLed: true,
                ledColor: k.habits,
                minWidth: 104,
                semanticLabel: h.name,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onToggle();
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Dünkü uyku özeti; dokununca Uyku ekranı.
class _SleepCard extends StatelessWidget {
  const _SleepCard({required this.status});

  final SleepStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final k = context.konsol;
    final e = status.entry;
    final label = KonsolText.label.copyWith(color: k.inkMuted);

    return Material(
      color: k.keySurface,
      shape: RoundedRectangleBorder(
        borderRadius: KonsolRadii.channelCardBr,
        side: BorderSide(color: k.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(Routes.sleep),
        child: Padding(
          padding: const EdgeInsets.all(KonsolSpacing.m),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            konsolUpper(
                                '${l10n.sleep} · ${l10n.sleepLastNight}',
                                locale),
                            style: label,
                          ),
                        ),
                        Text(
                          konsolUpper(
                              l10n.sleepGoal(
                                  formatDuration(l10n, status.goalMinutes)),
                              locale),
                          style: label,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (e == null)
                      Text(l10n.sleepNoEntry,
                          style: TextStyle(color: k.inkMuted))
                    else
                      Row(
                        children: [
                          Text(
                            '${formatTimeOfDay(e.bedTime.hour * 60 + e.bedTime.minute)}'
                            ' → '
                            '${formatTimeOfDay(e.wakeTime.hour * 60 + e.wakeTime.minute)}',
                            style: KonsolText.valueSmall.copyWith(color: k.ink),
                          ),
                          const SizedBox(width: KonsolSpacing.m),
                          Text(
                            konsolUpper(formatDuration(l10n, e.minutes), locale),
                            style:
                                KonsolText.valueMedium.copyWith(color: k.ink),
                          ),
                          const Spacer(),
                          if (e.quality != null)
                            Row(
                              children: [
                                for (var q = 1; q <= 5; q++) ...[
                                  Container(
                                    width: 6,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: q <= e.quality!
                                          ? k.habits
                                          : k.ledOff,
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(2)),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                ],
                              ],
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: KonsolSpacing.s),
              Icon(Icons.chevron_right, color: k.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
