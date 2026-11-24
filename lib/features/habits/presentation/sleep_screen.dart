import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/dates.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/habit_models.dart';
import '../data/habits_providers.dart';
import 'habit_format.dart';
import 'sleep_dial.dart';

/// Uyku kaydı: dün gece (bugün uyanılan gece). 24 saatlik kadranda yatış /
/// kalkış, ±15 dk, isteğe bağlı kalite, son 7 gece.
class SleepScreen extends ConsumerStatefulWidget {
  const SleepScreen({super.key});

  /// Yatış/kalkış dakikalarını uyanılan güne göre tarihlere çevirir.
  /// Yatış kalkıştan sonraysa (23:40 → 07:10) önceki gecedir.
  static (DateTime, DateTime) toDateTimes(String wakeDay, int bed, int wake) {
    final d = parseDayKey(wakeDay);
    final wakeAt = DateTime(d.year, d.month, d.day, wake ~/ 60, wake % 60);
    final sameDay = bed < wake;
    final bedAt = DateTime(
        d.year, d.month, d.day - (sameDay ? 0 : 1), bed ~/ 60, bed % 60);
    return (bedAt, wakeAt);
  }

  @override
  ConsumerState<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends ConsumerState<SleepScreen> {
  static const _defaultBed = 23 * 60;
  static const _defaultWake = 7 * 60;

  int _bed = _defaultBed;
  int _wake = _defaultWake;
  int? _quality;
  SleepHandle _selected = SleepHandle.bed;
  bool _initialized = false;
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

  void _initFrom(SleepStatus s) {
    _initialized = true;
    final e = s.entry;
    if (e == null) return;
    _bed = e.bedTime.hour * 60 + e.bedTime.minute;
    _wake = e.wakeTime.hour * 60 + e.wakeTime.minute;
    _quality = e.quality;
  }

  void _set(SleepHandle h, int minutes) => setState(() {
        final m = (minutes % 1440 + 1440) % 1440;
        if (h == SleepHandle.bed) {
          _bed = m;
        } else {
          _wake = m;
        }
      });

  void _nudge(int delta) {
    HapticFeedback.selectionClick();
    _set(_selected, (_selected == SleepHandle.bed ? _bed : _wake) + delta);
  }

  Future<void> _save(String day) async {
    final l10n = AppLocalizations.of(context);
    final (bedAt, wakeAt) = SleepScreen.toDateTimes(day, _bed, _wake);
    await ref.read(habitsRepositoryProvider).logSleep(
          bedTime: bedAt,
          wakeTime: wakeAt,
          quality: _quality,
        );
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    _showFlash(l10n.saved);
  }

  Future<void> _delete(SleepEntry e) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(habitsRepositoryProvider).deleteSleep(e.id);
    if (!mounted) return;
    setState(() {
      _bed = _defaultBed;
      _wake = _defaultWake;
      _quality = null;
    });
    _showFlash(l10n.bodyUndone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final today = todayKey();
    final status = ref.watch(sleepStatusProvider(today)).value;
    if (status != null && !_initialized) _initFrom(status);

    final minutes = sleepMinutes(_bed, _wake);
    final goal = status?.goalMinutes ?? 480;
    final diff = minutes - goal;
    final diffText = diff == 0
        ? '±0'
        : '${diff > 0 ? '+' : '−'}${formatDuration(l10n, diff.abs())}';
    final range = '${formatTimeOfDay(_bed)} → ${formatTimeOfDay(_wake)}';
    final wakeDay = DateFormat.MMMd(code).format(parseDayKey(today));

    final lcd = <String>[
      ?_flash,
      range,
      formatDuration(l10n, minutes),
      l10n.sleepWakeDay(wakeDay),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sleepLog)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
            KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.xxl),
        children: [
          LcdTicker(
            leading: konsolUpper(l10n.sleep, locale),
            text: konsolUpper(lcd.join(' · '), locale),
            trailing: _quality == null ? null : '$_quality/5',
          ),
          const SizedBox(height: KonsolSpacing.m),
          KonsolPanel(
            title: l10n.sleepLastNight,
            trailing: l10n.sleepGoal(formatDuration(l10n, goal)),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, c) => SleepDial(
                    size: math.min(c.maxWidth, 240),
                    bed: _bed,
                    wake: _wake,
                    selected: _selected,
                    onSelect: (h) => setState(() => _selected = h),
                    onChanged: _set,
                    semanticLabel: '${l10n.sleep} $range',
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          konsolUpper(formatDuration(l10n, minutes), locale),
                          style: KonsolText.valueMedium.copyWith(color: k.ink),
                        ),
                        Text(
                          konsolUpper(
                              '${l10n.sleepGoal(formatDuration(l10n, goal))}'
                              ' · $diffText',
                              locale),
                          style: KonsolText.label.copyWith(color: k.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: KonsolSpacing.m),
                Row(
                  children: [
                    KonsolKey(
                      label: '−15',
                      minWidth: 48,
                      height: 52,
                      padding: EdgeInsets.zero,
                      semanticLabel: l10n.sleepEarlier,
                      onPressed: () => _nudge(-15),
                    ),
                    const SizedBox(width: KonsolSpacing.s),
                    for (final (h, label, value) in [
                      (SleepHandle.bed, l10n.bedTime, _bed),
                      (SleepHandle.wake, l10n.wakeTime, _wake),
                    ]) ...[
                      Expanded(
                        child: KonsolKey(
                          expand: true,
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          selected: _selected == h,
                          showLed: true,
                          ledColor: k.habits,
                          semanticLabel: '$label ${formatTimeOfDay(value)}',
                          onPressed: () => setState(() => _selected = h),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                konsolUpper(label, locale),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  formatTimeOfDay(value),
                                  maxLines: 1,
                                  style: KonsolText.valueMedium
                                      .copyWith(color: k.ink),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: KonsolSpacing.s),
                    ],
                    KonsolKey(
                      label: '+15',
                      minWidth: 48,
                      height: 52,
                      padding: EdgeInsets.zero,
                      semanticLabel: l10n.sleepLater,
                      onPressed: () => _nudge(15),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: KonsolSpacing.m),
          KonsolPanel(
            title: l10n.sleepQuality,
            trailing: _quality == null
                ? null
                : sleepQualityLabel(l10n, _quality!),
            child: Row(
              children: [
                for (var q = 1; q <= 5; q++) ...[
                  if (q > 1) const SizedBox(width: KonsolSpacing.s),
                  Expanded(
                    child: KonsolKey(
                      label: '$q',
                      expand: true,
                      padding: EdgeInsets.zero,
                      selected: _quality == q,
                      showLed: true,
                      ledColor: k.habits,
                      semanticLabel: '$q · ${sleepQualityLabel(l10n, q)}',
                      onPressed: () => setState(
                          () => _quality = _quality == q ? null : q),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: KonsolSpacing.m),
          if (status != null) _week(status, l10n, code),
          const SizedBox(height: KonsolSpacing.l),
          Row(
            children: [
              if (status?.entry != null) ...[
                KonsolKey(
                  label: l10n.deleteEntry,
                  height: 48,
                  onPressed: () => _delete(status!.entry!),
                ),
                const SizedBox(width: KonsolSpacing.s),
              ],
              Expanded(
                child: KonsolKey(
                  label: '${l10n.save} · ${formatDuration(l10n, minutes)}',
                  style: KonsolKeyStyle.accent,
                  expand: true,
                  height: 48,
                  onPressed: minutes == 0 ? null : () => _save(today),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _week(SleepStatus s, AppLocalizations l10n, String code) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    const hours = 10;
    return KonsolPanel(
      title: l10n.sleepLast7,
      trailing: s.averageMinutes == null
          ? null
          : l10n.sleepAverage(formatDuration(l10n, s.averageMinutes!)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < s.week.length; i++)
            Expanded(
              child: Column(
                children: [
                  LedLadder(
                    value: math.min(
                        1.0, (s.week[i].entry?.minutes ?? 0) / 60 / hours),
                    count: hours,
                    length: 70,
                    thickness: 18,
                    color: i == s.week.length - 1
                        ? k.habits
                        : k.habits.withValues(alpha: 0.5),
                    semanticLabel: s.week[i].entry == null
                        ? null
                        : formatDuration(l10n, s.week[i].entry!.minutes),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    konsolUpper(
                        DateFormat.E(code).format(parseDayKey(s.week[i].day)),
                        locale),
                    style: KonsolText.label.copyWith(
                      color: i == s.week.length - 1 ? k.ink : k.inkMuted,
                      letterSpacing: 0,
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
