import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
          ],
        ),
      ),
    );
  }
}
