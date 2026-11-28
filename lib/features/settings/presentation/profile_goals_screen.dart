import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/db/app_database.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/settings_models.dart';
import '../data/settings_providers.dart';
import 'profile_form.dart';

/// Ayarlar → Profil ve hedefler: ad, doğum yılı, boy; su, uyku, hedef kilo;
/// zor gün oranı ve aylık hakkı. Kalori/makro hedefleri Beslenme'de.
class ProfileGoalsScreen extends ConsumerWidget {
  const ProfileGoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final goals = ref.watch(dailyGoalsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsProfileGoals)),
      body: Builder(builder: (context) {
        final p = profile.value;
        final g = goals.value;
        if (p != null && g != null) {
          return _ProfileGoalsForm(profile: p, goals: g);
        }
        final error = profile.error ?? goals.error;
        if (error != null) return Center(child: Text('$error'));
        return const Center(child: CircularProgressIndicator());
      }),
    );
  }
}

class _ProfileGoalsForm extends ConsumerStatefulWidget {
  const _ProfileGoalsForm({required this.profile, required this.goals});

  final UserProfileRow profile;
  final DailyGoals goals;

  @override
  ConsumerState<_ProfileGoalsForm> createState() => _ProfileGoalsFormState();
}

class _ProfileGoalsFormState extends ConsumerState<_ProfileGoalsForm> {
  ProfileDraft? _draft;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Taslak bir kez oluşturulur; DB sonradan değişse de yazılanlar kaybolmaz.
    _draft ??= ProfileDraft.from(
      widget.profile,
      widget.goals,
      widget.profile.unitSystem,
      Localizations.localeOf(context).languageCode,
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await _draft!.save(ref, widget.profile.unitSystem);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
      Navigator.of(context).maybePop();
    } on FormatException {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileInvalid)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final units = widget.profile.unitSystem;
    final draft = _draft!;
    void changed() => setState(() {});

    return ListView(
      padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
          KonsolSpacing.m, KonsolSpacing.screen, KonsolSpacing.xxl),
      children: [
        KonsolPanel(
          title: l10n.profileSection,
          child: ProfileFields(draft: draft, units: units),
        ),
        const SizedBox(height: KonsolSpacing.m),
        KonsolPanel(
          title: l10n.goalsDaily,
          child: GoalFields(draft: draft, units: units, onChanged: changed),
        ),
        const SizedBox(height: KonsolSpacing.m),
        KonsolPanel(
          title: '${KonsolChannel.nutrition.code} · ${l10n.goalsCalories}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.goalsCaloriesNote,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: KonsolSpacing.s),
              KonsolKey(
                label: l10n.goalsOpenNutrition,
                icon: Icons.restaurant_outlined,
                expand: true,
                onPressed: () => context.go(Routes.nutrition),
              ),
            ],
          ),
        ),
        const SizedBox(height: KonsolSpacing.m),
        KonsolPanel(
          title: l10n.easyDay,
          trailing: konsolUpper(l10n.easyDayInfo, locale),
          child: EasyDayFields(draft: draft, onChanged: changed),
        ),
        const SizedBox(height: KonsolSpacing.l),
        KonsolKey(
          key: const Key('profile-save'),
          label: l10n.save,
          style: KonsolKeyStyle.accent,
          expand: true,
          height: 48,
          onPressed: _saving ? null : _save,
        ),
        const SizedBox(height: KonsolSpacing.s),
        Text(
          l10n.goalsFromToday,
          textAlign: TextAlign.center,
          style: KonsolText.label.copyWith(color: k.inkMuted, letterSpacing: 0),
        ),
      ],
    );
  }
}
