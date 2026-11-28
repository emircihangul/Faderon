import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_info.dart';
import '../../../app/router.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../habits/presentation/habit_format.dart';
import '../data/settings_models.dart';
import '../data/settings_providers.dart';

/// Ayarlar — Konsol dilinde: LCD başlık, profil/hedef özeti, dil / birim /
/// tema tuş sıraları, hakkında.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _systemLocale = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final goals = ref.watch(dailyGoalsProvider).value ?? DailyGoals.defaults;
    final repo = ref.read(settingsRepositoryProvider);
    final locale = Localizations.localeOf(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (p) => ListView(
          padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
              KonsolSpacing.m, KonsolSpacing.screen, KonsolSpacing.xxl),
          children: [
            LcdTicker(
              leading: 'SYS',
              text: konsolUpper(
                p.displayName == null
                    ? l10n.appTitle
                    : l10n.settingsHello(p.displayName!),
                locale,
              ),
              trailing: 'v$appVersion',
            ),
            const SizedBox(height: KonsolSpacing.m),
            _ProfilePanel(profile: p, goals: goals),
            const SizedBox(height: KonsolSpacing.m),
            KonsolPanel(
              title: l10n.language,
              child: KonsolSelectRow<String>(
                key: const Key('settings-language'),
                options: [
                  (_systemLocale, l10n.languageSystem),
                  ('tr', 'Türkçe'),
                  ('en', 'English'),
                ],
                selected: p.locale ?? _systemLocale,
                onSelected: (s) =>
                    repo.setLocale(s == _systemLocale ? null : s),
              ),
            ),
            const SizedBox(height: KonsolSpacing.m),
            KonsolPanel(
              title: l10n.units,
              child: KonsolSelectRow<UnitSystem>(
                key: const Key('settings-units'),
                options: [
                  (UnitSystem.metric, l10n.unitsMetricKey),
                  (UnitSystem.imperial, l10n.unitsImperialKey),
                ],
                selected: p.unitSystem,
                onSelected: repo.setUnitSystem,
              ),
            ),
            const SizedBox(height: KonsolSpacing.m),
            KonsolPanel(
              title: l10n.theme,
              child: KonsolSelectRow<ThemePreference>(
                key: const Key('settings-theme'),
                options: [
                  (ThemePreference.system, l10n.themeSystem),
                  (ThemePreference.light, l10n.themeLight),
                  (ThemePreference.dark, l10n.themeDark),
                ],
                selected: p.themePreference,
                onSelected: repo.setThemePreference,
              ),
            ),
            const SizedBox(height: KonsolSpacing.m),
            const _AboutPanel(),
            if (kDebugMode) ...[
              const SizedBox(height: KonsolSpacing.m),
              KonsolPanel(
                title: 'DEV',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KonsolKey(
                      icon: Icons.tune,
                      label: 'Konsol bileşenleri',
                      expand: true,
                      onPressed: () => context.push(Routes.konsolGallery),
                    ),
                    const SizedBox(height: KonsolSpacing.s),
                    KonsolKey(
                      icon: Icons.waving_hand_outlined,
                      label: 'İlk açılışı göster',
                      expand: true,
                      onPressed: () => context.push(Routes.welcome),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Profil ve hedeflerin özeti + düzenleme tuşu.
class _ProfilePanel extends ConsumerWidget {
  const _ProfilePanel({required this.profile, required this.goals});

  final UserProfileRow profile;
  final DailyGoals goals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final k = context.konsol;
    final units = profile.unitSystem;
    const none = '—';

    final rows = <(String, String, Color?)>[
      (l10n.profileName, profile.displayName ?? none, null),
      (
        l10n.profileHeight,
        profile.heightCm == null
            ? none
            : formatLength(profile.heightCm!, units, code),
        null
      ),
      (l10n.water, '${formatMl(goals.waterMl, code)} ml', k.water),
      (l10n.sleep, formatDuration(l10n, goals.sleepMinutes), k.habits),
      (
        l10n.goalTargetWeight,
        goals.targetWeightKg == null
            ? none
            : formatWeight(goals.targetWeightKg!, units, code),
        k.body
      ),
      (
        l10n.easyDay,
        '${NumberFormat.percentPattern(code).format(profile.easyDayScale)}'
            ' · ${l10n.easyDaysPerMonthValue(profile.easyDaysPerMonth)}',
        null
      ),
    ];

    return KonsolPanel(
      title: l10n.settingsProfileGoals,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value, color) in rows)
            _Readout(label: label, value: value, ledColor: color),
          const SizedBox(height: KonsolSpacing.m),
          KonsolKey(
            key: const Key('settings-edit-profile'),
            label: l10n.edit,
            icon: Icons.edit_outlined,
            expand: true,
            onPressed: () => context.push(Routes.profileGoals),
          ),
        ],
      ),
    );
  }
}

/// Etiket ······ değer satırı (mono).
class _Readout extends StatelessWidget {
  const _Readout({required this.label, required this.value, this.ledColor});

  final String label;
  final String value;
  final Color? ledColor;

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: ledColor == null
                ? null
                : Align(
                    alignment: Alignment.centerLeft,
                    child: KonsolLed(on: true, color: ledColor)),
          ),
          Expanded(
            child: Text(
              konsolUpper(label, locale),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KonsolText.label.copyWith(color: k.inkMuted),
            ),
          ),
          const SizedBox(width: KonsolSpacing.s),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: KonsolText.valueSmall.copyWith(color: k.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutPanel extends StatelessWidget {
  const _AboutPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    return KonsolPanel(
      title: l10n.settingsAbout,
      trailing: l10n.settingsVersion(appVersion),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.settingsAboutBody, style: small),
          const SizedBox(height: KonsolSpacing.s),
          Text(l10n.settingsDataSource, style: small),
          const SizedBox(height: KonsolSpacing.xs),
          Text(l10n.settingsFonts, style: small),
          const SizedBox(height: KonsolSpacing.xs),
          Text(l10n.settingsDisclaimer, style: small),
          const SizedBox(height: KonsolSpacing.s),
          Align(
            alignment: Alignment.centerLeft,
            child: KonsolKey(
              label: l10n.settingsLicenses,
              onPressed: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: appVersion,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
