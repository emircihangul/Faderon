import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../../settings/presentation/profile_form.dart';

/// İlk açılış: 1) karşılama + dil / birim, 2) profil, 3) günlük hedefler.
/// "Atla" ya da "Başla" → bir daha gösterilmez, Bugün sekmesine geçer.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  static const steps = 3;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static const _systemLocale = 'system';

  int _step = 0;
  bool _busy = false;
  final _draft = ProfileDraft();
  bool _draftLoaded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final profile = ref.watch(profileProvider).value;
    final units = profile?.unitSystem ?? UnitSystem.metric;

    // Daha önce girilmiş değerler varsa (ayarlardan tekrar açıldıysa) getir.
    final goals = ref.watch(dailyGoalsProvider).value;
    if (!_draftLoaded && profile != null && goals != null) {
      _draftLoaded = true;
      final from = ProfileDraft.from(profile, goals, units, locale.languageCode);
      _draft
        ..name = from.name
        ..birthYear = from.birthYear
        ..height = from.height
        ..targetWeight = from.targetWeight
        ..waterMl = from.waterMl
        ..sleepMinutes = from.sleepMinutes
        ..easyDayScale = from.easyDayScale
        ..easyDaysPerMonth = from.easyDaysPerMonth;
    }

    final last = _step == WelcomeScreen.steps - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst şerit: adım LED'leri + Atla
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  KonsolSpacing.screen, KonsolSpacing.s, KonsolSpacing.s, 0),
              child: Row(
                children: [
                  for (var i = 0; i < WelcomeScreen.steps; i++) ...[
                    KonsolLed(on: i <= _step, size: 8),
                    const SizedBox(width: 6),
                  ],
                  const SizedBox(width: KonsolSpacing.xs),
                  Text(
                    konsolUpper(
                        l10n.welcomeStep(_step + 1, WelcomeScreen.steps),
                        locale),
                    style: KonsolText.label.copyWith(color: k.inkMuted),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('welcome-skip'),
                    onPressed: _busy ? null : _skip,
                    child: Text(konsolUpper(l10n.welcomeSkip, locale)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: KonsolMotion.reduced(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
                        KonsolSpacing.m, KonsolSpacing.screen, KonsolSpacing.l),
                    children: switch (_step) {
                      0 => _intro(profile?.locale, units),
                      1 => _profileStep(units),
                      _ => _goalsStep(units),
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
                  KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.l),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: KonsolKey(
                        key: const Key('welcome-back'),
                        label: l10n.welcomeBack,
                        expand: true,
                        height: 48,
                        onPressed:
                            _busy ? null : () => setState(() => _step--),
                      ),
                    ),
                    const SizedBox(width: KonsolSpacing.s),
                  ],
                  Expanded(
                    flex: 2,
                    child: KonsolKey(
                      key: const Key('welcome-next'),
                      label: last ? l10n.welcomeStart : l10n.welcomeNext,
                      style: KonsolKeyStyle.accent,
                      expand: true,
                      height: 48,
                      onPressed: _busy ? null : () => _next(units),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Adımlar ----------

  List<Widget> _intro(String? currentLocale, UnitSystem units) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(settingsRepositoryProvider);
    final theme = Theme.of(context).textTheme;
    return [
      const _ChannelBoot(),
      const SizedBox(height: KonsolSpacing.xl),
      Text(l10n.welcomeTitle, style: theme.headlineLarge),
      const SizedBox(height: KonsolSpacing.s),
      Text(l10n.welcomeBody,
          style: theme.bodyLarge?.copyWith(color: context.konsol.inkMuted)),
      const SizedBox(height: KonsolSpacing.xl),
      KonsolPanel(
        title: l10n.language,
        child: KonsolSelectRow<String>(
          key: const Key('welcome-language'),
          options: [
            (_systemLocale, l10n.languageSystem),
            ('tr', 'Türkçe'),
            ('en', 'English'),
          ],
          selected: currentLocale ?? _systemLocale,
          onSelected: (s) => repo.setLocale(s == _systemLocale ? null : s),
        ),
      ),
      const SizedBox(height: KonsolSpacing.m),
      KonsolPanel(
        title: l10n.units,
        child: KonsolSelectRow<UnitSystem>(
          key: const Key('welcome-units'),
          options: [
            (UnitSystem.metric, l10n.unitsMetricKey),
            (UnitSystem.imperial, l10n.unitsImperialKey),
          ],
          selected: units,
          onSelected: repo.setUnitSystem,
        ),
      ),
    ];
  }

  List<Widget> _profileStep(UnitSystem units) {
    final l10n = AppLocalizations.of(context);
    return [
      ..._heading(l10n.welcomeProfileTitle, l10n.welcomeProfileBody),
      KonsolPanel(
        title: l10n.profileSection,
        child: ProfileFields(
          draft: _draft,
          units: units,
          showCurrentWeight: true,
        ),
      ),
    ];
  }

  List<Widget> _goalsStep(UnitSystem units) {
    final l10n = AppLocalizations.of(context);
    return [
      ..._heading(l10n.welcomeGoalsTitle, l10n.welcomeGoalsBody),
      KonsolPanel(
        title: l10n.goalsDaily,
        child: GoalFields(
          draft: _draft,
          units: units,
          onChanged: () => setState(() {}),
        ),
      ),
    ];
  }

  List<Widget> _heading(String title, String body) {
    final theme = Theme.of(context).textTheme;
    return [
      Text(title, style: theme.headlineMedium),
      const SizedBox(height: KonsolSpacing.s),
      Text(body,
          style: theme.bodyMedium?.copyWith(color: context.konsol.inkMuted)),
      const SizedBox(height: KonsolSpacing.l),
    ];
  }

  // ---------- Eylemler ----------

  bool _valid(UnitSystem units) {
    try {
      _draft.parse(units);
      return true;
    } on FormatException {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context).profileInvalid)));
      return false;
    }
  }

  Future<void> _next(UnitSystem units) async {
    FocusScope.of(context).unfocus();
    if (_step == 1 && !_valid(units)) return;
    if (_step < WelcomeScreen.steps - 1) {
      setState(() => _step++);
      return;
    }
    if (!_valid(units)) return;
    setState(() => _busy = true);
    try {
      await _draft.save(ref, units, withCurrentWeight: true);
      await _finish();
    } on FormatException {
      if (!mounted) return;
      setState(() => _busy = false);
      _valid(units);
    }
  }

  Future<void> _skip() async {
    setState(() => _busy = true);
    await _finish();
  }

  Future<void> _finish() async {
    await ref.read(settingsRepositoryProvider).completeOnboarding();
    if (!mounted) return;
    // Ayarlar'dan tekrar açıldıysa geri dön; ilk açılışsa Bugün'e geç.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.today);
    }
  }
}

/// Karşılama LCD'si: beş kanal sırayla yanar, sonra "HAZIR".
class _ChannelBoot extends StatefulWidget {
  const _ChannelBoot();

  @override
  State<_ChannelBoot> createState() => _ChannelBootState();
}

class _ChannelBootState extends State<_ChannelBoot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boot = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (KonsolMotion.reduced(context)) {
      _boot.value = 1;
    } else {
      _boot.forward();
    }
  }

  @override
  void dispose() {
    _boot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final channels = [
      (KonsolChannel.workout, l10n.tabWorkout, k.workout),
      (KonsolChannel.nutrition, l10n.tabNutrition, k.nutrition),
      (KonsolChannel.water, l10n.water, k.water),
      (KonsolChannel.habits, l10n.tabHabits, k.habits),
      (KonsolChannel.body, l10n.tabBody, k.body),
    ];
    final lcd = KonsolText.lcd.copyWith(color: k.lcdForeground);
    final dim = k.lcdForeground.withValues(alpha: 0.35);

    return Semantics(
      label: l10n.welcomeTitle,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(KonsolSpacing.l),
          decoration: BoxDecoration(
            color: k.lcdBackground,
            borderRadius: KonsolRadii.panelBr,
          ),
          child: AnimatedBuilder(
            animation: _boot,
            builder: (context, _) {
              final t = _boot.value;
              final ready = t >= 1;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(konsolUpper(l10n.appTitle, locale), style: lcd),
                      const Spacer(),
                      Text(
                        ready ? konsolUpper(l10n.welcomeReady, locale) : '· · ·',
                        style: lcd.copyWith(color: ready ? null : dim),
                      ),
                    ],
                  ),
                  const SizedBox(height: KonsolSpacing.l),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < channels.length; i++)
                        _channel(
                          code: channels[i].$1.code,
                          label: channels[i].$2,
                          color: channels[i].$3,
                          // Her kanal sırayla, 0,15 aralıkla yanar.
                          on: ((t - i * 0.15) / 0.25).clamp(0.0, 1.0),
                          lcd: lcd,
                          dim: dim,
                          locale: locale,
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _channel({
    required String code,
    required String label,
    required Color color,
    required double on,
    required TextStyle lcd,
    required Color dim,
    required Locale locale,
  }) {
    final k = context.konsol;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(k.ledOff.withValues(alpha: 0.3), color, on),
            ),
          ),
          const SizedBox(height: KonsolSpacing.s),
          Text(code,
              style: lcd.copyWith(
                  fontSize: 11, color: Color.lerp(dim, k.lcdForeground, on))),
          const SizedBox(height: 2),
          Text(
            konsolUpper(label, locale),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KonsolText.label.copyWith(
                fontSize: 9, letterSpacing: 0.5, color: dim),
          ),
        ],
      ),
    );
  }
}
