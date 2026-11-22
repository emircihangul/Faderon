import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../data/rest_timer.dart';
import '../data/session_models.dart';
import '../data/workout_providers.dart';
import 'workout_format.dart';

/// Devam eden antrenman: sekans ızgarası, seçili egzersizin girişleri
/// (ağırlık düğmesi, tekrar tuşları...), "Seti kaydet", dinlenme sayacı.
class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  /// Seçili egzersiz (workoutExerciseId). null → listedeki son egzersiz.
  String? _selectedId;

  /// Girişlerin hangi egzersize göre doldurulduğu.
  String? _initializedFor;
  bool _initializedWithHistory = false;

  /// Kullanıcı girişlerle oynadıysa geçmiş geç gelse de üzerine yazma.
  bool _touched = false;

  // Girişler (seçili birimde).
  double _weight = 20;
  int _reps = 8;
  double _seconds = 60;
  double _km = 1;
  int _minutes = 10;

  // LCD'de birkaç saniye görünen mesaj (yeni rekor, dinlenme bitti).
  String? _flash;
  DateTime? _flashUntil;

  bool _busy = false;
  late final Timer _tick;

  static const _quickReps = [5, 6, 8, 10, 12, 15];

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  void _onTick() {
    if (!mounted) return;
    final rest = ref.read(restTimerProvider);
    if (rest.isActive && rest.remaining() == Duration.zero) {
      ref.read(restTimerProvider.notifier).stop();
      HapticFeedback.heavyImpact();
      _showFlash(AppLocalizations.of(context).restDone);
    }
    setState(() {});
  }

  void _showFlash(String text) {
    _flash = text;
    _flashUntil = DateTime.now().add(const Duration(seconds: 4));
  }

  void _select(String workoutExerciseId) {
    if (workoutExerciseId == _selectedId) return;
    setState(() {
      _selectedId = workoutExerciseId;
      _initializedFor = null;
    });
  }

  SessionExercise? _current(WorkoutSession s) {
    if (s.exercises.isEmpty) return null;
    for (final e in s.exercises) {
      if (e.workoutExerciseId == _selectedId) return e;
    }
    return s.exercises.last;
  }

  /// Girişleri bu oturumdaki son setten, yoksa geçen seferin ilk setinden,
  /// o da yoksa varsayılanlardan doldurur.
  void _initInputs(SessionExercise ex, ExerciseHistory? h, UnitSystem u) {
    final SetEntry? src;
    if (ex.sets.isNotEmpty) {
      src = ex.sets.last;
    } else if (h != null && h.lastSets.isNotEmpty) {
      src = h.lastSets.first;
    } else {
      src = null;
    }

    final kg = src?.weightKg ?? (u == UnitSystem.metric ? 20 : lbToKg(45));
    _weight = Knob.snap(displayWeight(kg, u),
        step: weightStep(u), min: 0, max: weightMax(u));
    _reps = (src?.reps ?? 8).clamp(1, 999);
    _seconds =
        Knob.snap((src?.durationSec ?? 60).toDouble(), step: 5, min: 5, max: 3600);
    _km = Knob.snap((src?.distanceM ?? 1000) / 1000, step: 0.1, min: 0, max: 100);
    _minutes = ((src?.durationSec ?? 600) / 60).round().clamp(1, 600);

    _initializedFor = ex.workoutExerciseId;
    _initializedWithHistory = h != null;
    _touched = false;
  }

  void _touch(VoidCallback change) => setState(() {
        change();
        _touched = true;
      });

  // ---------- Eylemler ----------

  Future<void> _addExercise(WorkoutSession s) async {
    final exerciseId = await context.push<String>(Routes.pickExercise);
    if (exerciseId == null || !mounted) return;
    final id =
        await ref.read(workoutRepositoryProvider).addExercise(s.id, exerciseId);
    if (mounted) _select(id);
  }

  Future<void> _logSet(
      SessionExercise ex, ExerciseHistory? h, UnitSystem u) async {
    if (_busy) return;
    _busy = true;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    double? kg;
    int? reps;
    int? sec;
    double? meters;
    switch (ex.tracking) {
      case ExerciseTracking.weightReps:
        kg = weightToKg(_weight, u);
        reps = _reps;
      case ExerciseTracking.reps:
        reps = _reps;
      case ExerciseTracking.duration:
        sec = _seconds.round();
      case ExerciseTracking.distanceDuration:
        meters = _km * 1000;
        sec = _minutes * 60;
    }
    try {
      await ref.read(workoutRepositoryProvider).logSet(
            ex.workoutExerciseId,
            reps: reps,
            weightKg: kg,
            durationSec: sec,
            distanceM: meters,
          );
      HapticFeedback.mediumImpact();
      ref.read(restTimerProvider.notifier).start();

      // Rekor: bu oturumdaki önceki setler de sayılır.
      final best = [
        h?.bestWeightKg ?? 0,
        for (final s in ex.sets) s.weightKg ?? 0,
      ].reduce((a, b) => a > b ? a : b);
      final hadBefore = h?.bestWeightKg != null || ex.sets.isNotEmpty;
      if (kg != null && kg > 0 && hadBefore && kg > best + 1e-6) {
        HapticFeedback.heavyImpact();
        _showFlash(konsolUpper(
          '${l10n.newRecord} · ${formatNumber(_weight, locale.languageCode)} ${weightUnit(u)}',
          locale,
        ));
      }
    } finally {
      _busy = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _undo(SessionExercise ex) async {
    if (ex.sets.isEmpty) return;
    await ref.read(workoutRepositoryProvider).deleteSet(ex.sets.last.id);
    ref.read(restTimerProvider.notifier).stop();
    if (mounted) setState(() => _initializedFor = null);
  }

  Future<bool> _confirm(String text, String action) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _remove(SessionExercise ex) async {
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
        l10n.removeExerciseQuestion(ex.name), l10n.removeExercise)) {
      return;
    }
    await ref.read(workoutRepositoryProvider).removeExercise(ex.workoutExerciseId);
    if (mounted) {
      setState(() {
        _selectedId = null;
        _initializedFor = null;
      });
    }
  }

  Future<void> _finish(WorkoutSession s) async {
    final l10n = AppLocalizations.of(context);
    final empty = s.setCount == 0;
    final ok = await _confirm(
      empty ? l10n.discardWorkoutQuestion : l10n.finishWorkoutQuestion,
      empty ? l10n.discard : l10n.finishWorkout,
    );
    if (!ok) return;
    final repo = ref.read(workoutRepositoryProvider);
    ref.read(restTimerProvider.notifier).stop();
    if (empty) {
      await repo.deleteWorkout(s.id);
    } else {
      await repo.finishWorkout(s.id);
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.workout);
    }
  }

  // ---------- Arayüz ----------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final session = ref.watch(activeWorkoutProvider(code));
    final s = session.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabWorkout),
        actions: [
          if (s != null)
            TextButton(
              onPressed: () => _finish(s),
              child: Text(l10n.finishWorkout),
            ),
        ],
      ),
      body: session.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (s) => s == null ? _noWorkout(l10n) : _body(s),
      ),
    );
  }

  Widget _noWorkout(AppLocalizations l10n) => Center(
        child: KonsolKey(
          label: l10n.startWorkout,
          style: KonsolKeyStyle.accent,
          onPressed: () => ref.read(workoutRepositoryProvider).startWorkout(),
        ),
      );

  Widget _body(WorkoutSession s) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final units = ref.watch(unitSystemProvider);
    final rest = ref.watch(restTimerProvider);
    final k = context.konsol;
    final current = _current(s);

    final history = current == null
        ? null
        : ref.watch(exerciseHistoryProvider(current.exerciseId)).value;
    if (current != null &&
        (_initializedFor != current.workoutExerciseId ||
            (!_initializedWithHistory && history != null && !_touched))) {
      _initInputs(current, history, units);
    }

    final now = DateTime.now();
    final nextSet = (current?.sets.length ?? 0) + 1;
    final currentLine = current == null
        ? l10n.emptyWorkout
        : '${current.name} · SET $nextSet';

    // LCD: mesaj > dinlenme > geçen süre.
    final String lcdLeading;
    final String lcdText;
    final String lcdTrailing;
    if (_flash != null && _flashUntil != null && now.isBefore(_flashUntil!)) {
      lcdLeading = KonsolChannel.workout.code;
      lcdText = konsolUpper(_flash!, locale);
      lcdTrailing = formatClock(s.duration(now));
    } else if (rest.isActive) {
      lcdLeading = konsolUpper(l10n.rest, locale);
      lcdText = konsolUpper(
          current == null ? '' : '${l10n.nextUp}: $currentLine', locale);
      lcdTrailing = formatClock(rest.remaining(now));
    } else {
      lcdLeading = KonsolChannel.workout.code;
      lcdText = konsolUpper(currentLine, locale);
      lcdTrailing = formatClock(s.duration(now));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen, KonsolSpacing.s,
          KonsolSpacing.screen, KonsolSpacing.xxl),
      children: [
        LcdTicker(leading: lcdLeading, text: lcdText, trailing: lcdTrailing),
        if (rest.isActive) ...[
          const SizedBox(height: KonsolSpacing.s),
          _restControls(l10n),
        ],
        const SizedBox(height: KonsolSpacing.l),
        if (s.exercises.isNotEmpty)
          SequencerGrid(
            color: k.workout,
            rows: [
              for (final e in s.exercises)
                SequencerRow(
                  id: e.workoutExerciseId,
                  label: e.name,
                  cells: [
                    for (final set in e.sets)
                      SeqCell.done(formatSetShort(set, e.tracking, units, code)),
                    if (e.workoutExerciseId == current?.workoutExerciseId)
                      const SeqCell.next()
                    else if (e.sets.isEmpty)
                      const SeqCell.planned(),
                  ],
                ),
            ],
            onRowTap: (r) => _select(s.exercises[r].workoutExerciseId),
            onCellTap: (r, _) => _select(s.exercises[r].workoutExerciseId),
          ),
        const SizedBox(height: KonsolSpacing.m),
        KonsolKey(
          icon: Icons.add,
          label: l10n.addExercise,
          expand: true,
          style: current == null ? KonsolKeyStyle.accent : KonsolKeyStyle.normal,
          onPressed: () => _addExercise(s),
        ),
        if (current != null) ...[
          const SizedBox(height: KonsolSpacing.l),
          _exercisePanel(current, history, units),
        ],
      ],
    );
  }

  Widget _restControls(AppLocalizations l10n) {
    final timer = ref.read(restTimerProvider.notifier);
    return Row(
      children: [
        KonsolKey(
          label: '−15 ${l10n.unitSec}',
          onPressed: () => timer.adjust(const Duration(seconds: -15)),
        ),
        const SizedBox(width: KonsolSpacing.s),
        KonsolKey(
          label: '+15 ${l10n.unitSec}',
          onPressed: () => timer.adjust(const Duration(seconds: 15)),
        ),
        const SizedBox(width: KonsolSpacing.s),
        Expanded(
          child: KonsolKey(
            label: l10n.restSkip,
            expand: true,
            onPressed: timer.stop,
          ),
        ),
      ],
    );
  }

  Widget _exercisePanel(
      SessionExercise ex, ExerciseHistory? h, UnitSystem units) {
    final l10n = AppLocalizations.of(context);
    final k = context.konsol;

    return Container(
      padding: const EdgeInsets.all(KonsolSpacing.l),
      decoration: BoxDecoration(
        color: k.panel,
        borderRadius: KonsolRadii.panelBr,
        border: Border.all(color: k.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ex.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.removeExercise,
                onPressed: () => _remove(ex),
              ),
            ],
          ),
          _lastTime(ex, h, units),
          const SizedBox(height: KonsolSpacing.l),
          ..._inputs(ex, h, units),
          const SizedBox(height: KonsolSpacing.l),
          Row(
            children: [
              KonsolKey(
                icon: Icons.undo,
                label: l10n.undo,
                onPressed: ex.sets.isEmpty ? null : () => _undo(ex),
              ),
              const SizedBox(width: KonsolSpacing.s),
              Expanded(
                child: KonsolKey(
                  label: l10n.logSet,
                  style: KonsolKeyStyle.accent,
                  expand: true,
                  height: 48,
                  onPressed: () => _logSet(ex, h, units),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lastTime(SessionExercise ex, ExerciseHistory? h, UnitSystem units) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final label = KonsolText.label.copyWith(color: k.inkMuted);

    if (h == null) return const SizedBox(height: 16);
    if (h.lastSets.isEmpty) {
      return Text(konsolUpper(l10n.firstTime, locale), style: label);
    }
    final date = DateFormat.MMMd(code).format(h.lastDate!);
    final sets = h.lastSets
        .map((s) => formatSetShort(s, ex.tracking, units, code))
        .join('   ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(konsolUpper('${l10n.lastTime} · $date', locale), style: label),
        const SizedBox(height: 2),
        Text(sets, style: KonsolText.valueSmall.copyWith(color: k.ink)),
      ],
    );
  }

  List<Widget> _inputs(SessionExercise ex, ExerciseHistory? h, UnitSystem u) {
    final l10n = AppLocalizations.of(context);
    final k = context.konsol;
    final best = h?.bestWeightKg;

    switch (ex.tracking) {
      case ExerciseTracking.weightReps:
        return [
          Center(
            child: Knob(
              value: _weight,
              step: weightStep(u),
              max: weightMax(u),
              unit: weightUnit(u),
              recordFrom: best == null ? null : displayWeight(best, u),
              recordLabel: l10n.record,
              color: k.workout,
              semanticLabel: weightUnit(u),
              onChanged: (v) => _touch(() => _weight = v),
            ),
          ),
          const SizedBox(height: KonsolSpacing.l),
          _repsPicker(l10n),
        ];
      case ExerciseTracking.reps:
        return [_repsPicker(l10n)];
      case ExerciseTracking.duration:
        return [
          Center(
            child: Knob(
              value: _seconds,
              step: 5,
              min: 5,
              max: 3600,
              unit: l10n.duration,
              format: (v) => formatShortClock(v.round()),
              color: k.workout,
              semanticLabel: l10n.duration,
              onChanged: (v) => _touch(() => _seconds = v),
            ),
          ),
        ];
      case ExerciseTracking.distanceDuration:
        return [
          Center(
            child: Knob(
              value: _km,
              step: 0.1,
              max: 100,
              degreesPerStep: 10,
              unit: 'km',
              color: k.workout,
              semanticLabel: l10n.distance,
              onChanged: (v) => _touch(() => _km = v),
            ),
          ),
          const SizedBox(height: KonsolSpacing.l),
          _stepper(
            label: l10n.duration,
            value: '$_minutes ${l10n.unitMin}',
            onMinus: _minutes > 1 ? () => _touch(() => _minutes--) : null,
            onPlus: () => _touch(() => _minutes++),
          ),
        ];
    }
  }

  Widget _repsPicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepper(
          label: l10n.reps,
          value: '$_reps',
          onMinus: _reps > 1 ? () => _touch(() => _reps--) : null,
          onPlus: () => _touch(() => _reps++),
        ),
        const SizedBox(height: KonsolSpacing.s),
        Row(
          children: [
            for (final (i, r) in _quickReps.indexed) ...[
              if (i > 0) const SizedBox(width: KonsolSpacing.xs),
              Expanded(
                child: KonsolKey(
                  label: '$r',
                  expand: true,
                  minWidth: 0,
                  padding: EdgeInsets.zero,
                  selected: _reps == r,
                  ledColor: context.konsol.workout,
                  onPressed: () => _touch(() => _reps = r),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _stepper({
    required String label,
    required String value,
    VoidCallback? onMinus,
    VoidCallback? onPlus,
  }) {
    final locale = Localizations.localeOf(context);
    final k = context.konsol;
    return Row(
      children: [
        Expanded(
          child: Text(
            konsolUpper(label, locale),
            style: KonsolText.label.copyWith(color: k.inkMuted),
          ),
        ),
        KonsolKey(icon: Icons.remove, onPressed: onMinus, semanticLabel: '−'),
        SizedBox(
          width: 88,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: KonsolText.valueMedium.copyWith(color: k.ink),
          ),
        ),
        KonsolKey(icon: Icons.add, onPressed: onPlus, semanticLabel: '+'),
      ],
    );
  }
}
