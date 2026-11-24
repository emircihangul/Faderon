import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../data/body_models.dart';
import '../data/body_providers.dart';
import 'body_format.dart';

/// Vücut sekmesi (CH5): ölçü seç → döner düğmeyle ayarla → kaydet.
/// Altta seçili ölçünün son 10 kaydı LED sütunlarıyla.
class BodyScreen extends ConsumerStatefulWidget {
  const BodyScreen({super.key});

  @override
  ConsumerState<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends ConsumerState<BodyScreen> {
  static const double _nudgeKeyWidth = 56;

  BodyMetric _selected = BodyMetric.weight;

  /// Düğmede ayarlanan ama henüz kaydedilmemiş değerler (metrik).
  final _draft = <BodyMetric, double>{};

  /// Bu ekranda yapılan kayıtlar, eskiden yeniye ("Geri al" sırayla siler).
  final _saved = <(String, BodyMetric)>[];

  /// LCD'de kısa süre gösterilen mesaj ("KAYDEDİLDİ").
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

  Future<void> _save(BodyMetric m, double metricValue) async {
    final l10n = AppLocalizations.of(context);
    try {
      final id =
          await ref.read(bodyRepositoryProvider).addMeasurement(m, metricValue);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() => _saved.add((id, m)));
      _showFlash(l10n.bodySaved);
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${e.message}')));
    }
  }

  /// En son kaydı siler; düğme de o ölçünün (artık) son kaydına döner.
  Future<void> _undo() async {
    if (_saved.isEmpty) return;
    final (id, metric) = _saved.removeLast();
    final l10n = AppLocalizations.of(context);
    await ref.read(bodyRepositoryProvider).deleteMeasurement(id);
    if (!mounted) return;
    HapticFeedback.lightImpact();
    setState(() {
      _draft.remove(metric);
      _selected = metric;
    });
    _showFlash(l10n.bodyUndone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final units = ref.watch(unitSystemProvider);
    final summaries = ref.watch(bodySummariesProvider).value ??
        const <BodyMetricSummary>[];
    final history =
        ref.watch(bodyHistoryProvider(_selected)).value ?? const <BodyEntry>[];
    final targetKg = ref.watch(targetWeightKgProvider).value;

    BodyMetricSummary? summaryOf(BodyMetric m) {
      for (final s in summaries) {
        if (s.metric == m) return s;
      }
      return null;
    }

    final m = _selected;
    final summary = summaryOf(m);
    final step = bodyStep(m, units);
    final range = bodyRange(m, units);
    final unit = bodyUnitLabel(m, units);
    final name = bodyMetricLabel(l10n, m);
    final latest = summary?.latest;
    final draftMetric = _draft[m] ?? latest?.value ?? bodyDefaultMetric(m);
    final display = bodySnap(bodyToDisplay(m, draftMetric, units), step, range);
    final latestDisplay =
        latest == null ? null : bodyToDisplay(m, latest.value, units);
    final diff = latestDisplay == null ? null : display - latestDisplay;
    final changed = diff == null || diff.abs() >= step / 2;
    final valueText = '${formatBodyValue(display, code)} $unit';

    // LCD: mesaj > hedef kilo > son kayıt.
    final parts = <String>[];
    if (_flash != null) parts.add(_flash!);
    parts.add('$name $valueText');
    if (m == BodyMetric.weight && targetKg != null) {
      final t = bodyToDisplay(m, targetKg, units);
      parts.add('${l10n.bodyGoal} ${formatBodyValue(t, code)}');
      parts.add('${l10n.bodyToGo} ${formatBodyValue((display - t).abs(), code)}');
    } else if (latestDisplay != null && _flash == null) {
      parts.add('${l10n.bodyLast} ${formatBodyValue(latestDisplay, code)}');
    }

    final String status;
    if (diff == null) {
      status = l10n.bodyFirstEntry;
    } else if (changed) {
      status = '${l10n.bodyChange} ${formatBodyChange(diff, step, code)}';
    } else {
      status = l10n.bodyLogged;
    }

    return TabPage(
      title: l10n.tabBody,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
            KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.xxl),
        children: [
          LcdTicker(
            leading: KonsolChannel.body.code,
            text: konsolUpper(parts.join(' · '), locale),
            trailing: konsolUpper(
                DateFormat.MMMd(code).format(DateTime.now()), locale),
          ),
          const SizedBox(height: KonsolSpacing.m),
          _Panel(
            title: l10n.bodySelectMetric,
            trailing: l10n.bodyLastChange,
            child: _metricGrid(summaryOf, units, l10n, locale),
          ),
          const SizedBox(height: KonsolSpacing.m),
          _Panel(
            title: '$name · $unit',
            trailingWidget: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KonsolLed(on: changed, color: context.konsol.body),
                const SizedBox(width: 6),
                Text(
                  konsolUpper(status, locale),
                  style: KonsolText.label
                      .copyWith(color: context.konsol.inkMuted),
                ),
              ],
            ),
            child: _dial(m, display, step, range, unit, name, valueText,
                units, l10n, code),
          ),
          const SizedBox(height: KonsolSpacing.m),
          _Panel(
            title: history.isEmpty
                ? name
                : '${l10n.bodyLastEntries(history.length)} · $name',
            trailing: history.isEmpty
                ? null
                : _rangeText(history, m, units, code),
            child: _historyBars(history, m, units, step, l10n),
          ),
        ],
      ),
    );
  }

  // ---------- Ölçü tuşları (3 × 3) ----------

  Widget _metricGrid(
    BodyMetricSummary? Function(BodyMetric) summaryOf,
    UnitSystem units,
    AppLocalizations l10n,
    Locale locale,
  ) {
    const metrics = BodyMetric.values;
    const perRow = 3;
    return Column(
      children: [
        for (var r = 0; r * perRow < metrics.length; r++)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : KonsolSpacing.s),
            child: Row(
              children: [
                for (var c = 0; c < perRow; c++) ...[
                  if (c > 0) const SizedBox(width: KonsolSpacing.s),
                  Expanded(
                    child: r * perRow + c < metrics.length
                        ? _metricTile(metrics[r * perRow + c],
                            summaryOf(metrics[r * perRow + c]), units, l10n,
                            locale)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _metricTile(
    BodyMetric m,
    BodyMetricSummary? s,
    UnitSystem units,
    AppLocalizations l10n,
    Locale locale,
  ) {
    final k = context.konsol;
    final code = locale.languageCode;
    final latest = s?.latest;
    final previous = s?.previous;
    final value = latest == null
        ? '—'
        : formatBodyValue(bodyToDisplay(m, latest.value, units), code);
    final delta = latest != null && previous != null
        ? formatBodyChange(
            bodyToDisplay(m, latest.value, units) -
                bodyToDisplay(m, previous.value, units),
            bodyStep(m, units),
            code)
        : '';
    final label = bodyMetricLabel(l10n, m);
    final selected = m == _selected;

    return KonsolKey(
      selected: selected,
      showLed: true,
      ledColor: k.body,
      expand: true,
      height: 52,
      padding: const EdgeInsets.fromLTRB(KonsolSpacing.s, 6, 6, 6),
      semanticLabel:
          '$label ${latest == null ? '' : '$value ${bodyUnitLabel(m, units)}'}',
      onPressed: () => setState(() => _selected = m),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              konsolUpper(m == BodyMetric.bodyFat ? '$label %' : label, locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KonsolText.label.copyWith(color: k.inkMuted),
            ),
            Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: value,
                  style: KonsolText.valueSmall.copyWith(color: k.ink),
                ),
                if (delta.isNotEmpty)
                  TextSpan(
                    text: ' $delta',
                    style: KonsolText.label
                        .copyWith(color: k.inkMuted, letterSpacing: 0),
                  ),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Döner düğme + kaydet ----------

  Widget _dial(
    BodyMetric m,
    double display,
    double step,
    (double, double) range,
    String unit,
    String name,
    String valueText,
    UnitSystem units,
    AppLocalizations l10n,
    String code,
  ) {
    final k = context.konsol;
    final (lo, hi) = range;
    final stepText = formatBodyValue(step, code);

    void set(double v) => setState(
        () => _draft[m] = bodyToMetric(m, bodySnap(v, step, range), units));

    Widget nudgeKey(String label, String semantic, VoidCallback? onPressed) =>
        SizedBox(
          width: _nudgeKeyWidth,
          child: KonsolKey(
            label: label,
            expand: true,
            height: 52,
            padding: EdgeInsets.zero,
            semanticLabel: semantic,
            onPressed: onPressed,
          ),
        );

    return Column(
      children: [
        LayoutBuilder(builder: (context, constraints) {
          // Dar ekranda düğme küçülür; tuşlar hep yanında kalır.
          final knobSize = (constraints.maxWidth -
                  2 * (_nudgeKeyWidth + KonsolSpacing.s))
              .clamp(120.0, 168.0);
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              nudgeKey(
                '−$stepText',
                l10n.decreaseBy('$stepText $unit'),
                display - step >= lo - 1e-9 ? () => set(display - step) : null,
              ),
              const SizedBox(width: KonsolSpacing.s),
              Knob(
                key: ValueKey('${m.name}-${units.name}'),
                value: display,
                min: lo,
                max: hi,
                step: step,
                degreesPerStep: 10,
                size: knobSize,
                unit: unit,
                color: k.body,
                format: (v) => formatBodyValue(v, code),
                semanticLabel: name,
                onChanged: set,
              ),
              const SizedBox(width: KonsolSpacing.s),
              nudgeKey(
                '+$stepText',
                l10n.increaseBy('$stepText $unit'),
                display + step <= hi + 1e-9 ? () => set(display + step) : null,
              ),
            ],
          );
        }),
        const SizedBox(height: KonsolSpacing.l),
        Row(
          children: [
            if (_saved.isNotEmpty) ...[
              KonsolKey(label: l10n.undo, height: 48, onPressed: _undo),
              const SizedBox(width: KonsolSpacing.s),
            ],
            Expanded(
              child: KonsolKey(
                label: '${l10n.save} · $valueText',
                style: KonsolKeyStyle.accent,
                expand: true,
                height: 48,
                onPressed: () => _save(m, bodyToMetric(m, display, units)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------- Son 10 kayıt ----------

  String _rangeText(
      List<BodyEntry> h, BodyMetric m, UnitSystem units, String code) {
    final values = h.map((e) => bodyToDisplay(m, e.value, units));
    final lo = values.reduce(math.min), hi = values.reduce(math.max);
    return '${formatBodyValue(lo, code)} – ${formatBodyValue(hi, code)}';
  }

  Widget _historyBars(List<BodyEntry> h, BodyMetric m, UnitSystem units,
      double step, AppLocalizations l10n) {
    final k = context.konsol;
    if (h.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: KonsolSpacing.m),
        child: Text(l10n.bodyNoEntries, style: TextStyle(color: k.inkMuted)),
      );
    }
    const segments = 7;
    final values = [for (final e in h) bodyToDisplay(m, e.value, units)];
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = math.max(hi - lo, step * 4);

    return Semantics(
      label: '${l10n.bodyLastEntries(h.length)}: '
          '${values.map((v) => formatBodyValue(v, Localizations.localeOf(context).languageCode)).join(', ')}',
      excludeSemantics: true,
      child: SizedBox(
        height: 64,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Center(
                  child: LedLadder(
                    value: (1 + ((values[i] - lo) / span * (segments - 1)).round()) /
                        segments,
                    count: segments,
                    length: 64,
                    thickness: 18,
                    color: i == values.length - 1
                        ? k.body
                        : k.body.withValues(alpha: 0.45),
                    pulseLast: i == values.length - 1,
                  ),
                ),
              ),
            // 10'dan az kayıt varsa sütunlar sola yaslı dursun.
            for (var i = values.length; i < 10; i++)
              const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

/// Konsol paneli: başlık satırı (etiket + sağda bilgi) ve içerik.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    this.trailing,
    this.trailingWidget,
    required this.child,
  });

  final String title;
  final String? trailing;
  final Widget? trailingWidget;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final label = KonsolText.label.copyWith(color: k.inkMuted);
    return Container(
      padding: const EdgeInsets.all(KonsolSpacing.m),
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
                  konsolUpper(title, locale),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: label,
                ),
              ),
              if (trailingWidget != null)
                trailingWidget!
              else if (trailing != null)
                Text(konsolUpper(trailing!, locale), style: label),
            ],
          ),
          const SizedBox(height: KonsolSpacing.s),
          child,
        ],
      ),
    );
  }
}
