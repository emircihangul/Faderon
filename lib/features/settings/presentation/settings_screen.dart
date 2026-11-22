import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../l10n/app_localizations.dart';
import '../data/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _systemLocale = 'system';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final repo = ref.read(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (p) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                    value: _systemLocale, label: Text(l10n.languageSystem)),
                const ButtonSegment(value: 'tr', label: Text('Türkçe')),
                const ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {p.locale ?? _systemLocale},
              onSelectionChanged: (s) => repo.setLocale(
                  s.first == _systemLocale ? null : s.first),
            ),
            const SizedBox(height: 24),
            Text(l10n.units, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<UnitSystem>(
              segments: [
                ButtonSegment(
                    value: UnitSystem.metric, label: Text(l10n.unitsMetric)),
                ButtonSegment(
                    value: UnitSystem.imperial,
                    label: Text(l10n.unitsImperial)),
              ],
              selected: {p.unitSystem},
              onSelectionChanged: (s) => repo.setUnitSystem(s.first),
            ),
            const SizedBox(height: 24),
            Text(l10n.theme, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ThemePreference>(
              segments: [
                ButtonSegment(
                    value: ThemePreference.system,
                    label: Text(l10n.themeSystem)),
                ButtonSegment(
                    value: ThemePreference.light, label: Text(l10n.themeLight)),
                ButtonSegment(
                    value: ThemePreference.dark, label: Text(l10n.themeDark)),
              ],
              selected: {p.themePreference},
              onSelectionChanged: (s) => repo.setThemePreference(s.first),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.tune),
                title: const Text('Konsol bileşenleri (geliştirici)'),
                onTap: () => context.push(Routes.konsolGallery),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
