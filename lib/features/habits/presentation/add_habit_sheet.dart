import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/enums.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/habits_providers.dart';

/// Alışkanlık ekleme formunu alttan açar.
Future<void> showAddHabitSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.konsol.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(KonsolRadii.panel)),
      ),
      builder: (context) => const AddHabitSheet(),
    );

/// Ad + tür (evet/hayır ya da sayı); sayıda günlük hedef, birim ve adım.
class AddHabitSheet extends ConsumerStatefulWidget {
  const AddHabitSheet({super.key});

  /// "2,5" ya da "2.5" → 2.5; geçersizse null.
  static double? parseNumber(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  ConsumerState<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<AddHabitSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _unit = TextEditingController();
  final _step = TextEditingController(text: '1');
  HabitKind _kind = HabitKind.boolean;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _unit.dispose();
    _step.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final isCount = _kind == HabitKind.count;
    setState(() => _saving = true);
    try {
      await ref.read(habitsRepositoryProvider).addHabit(
            name: _name.text,
            kind: _kind,
            target: isCount ? AddHabitSheet.parseNumber(_target.text) : null,
            unit: isCount ? _unit.text : null,
            step: isCount ? (AddHabitSheet.parseNumber(_step.text) ?? 1) : 1,
          );
      if (mounted) Navigator.pop(context);
    } on ArgumentError {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.habitInvalid)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final k = context.konsol;
    final isCount = _kind == HabitKind.count;
    const number = TextInputType.numberWithOptions(decimal: true);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        KonsolSpacing.l,
        KonsolSpacing.l,
        KonsolSpacing.l,
        KonsolSpacing.l + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            konsolUpper(
                '${KonsolChannel.habits.code} · ${l10n.addHabit}', locale),
            style: KonsolText.label.copyWith(color: k.inkMuted),
          ),
          const SizedBox(height: KonsolSpacing.m),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.habitName,
              hintText: l10n.habitNameHint,
            ),
          ),
          const SizedBox(height: KonsolSpacing.m),
          Row(
            children: [
              for (final (kind, label) in [
                (HabitKind.boolean, l10n.habitKindCheck),
                (HabitKind.count, l10n.habitKindCount),
              ]) ...[
                Expanded(
                  child: KonsolKey(
                    label: label,
                    expand: true,
                    selected: _kind == kind,
                    showLed: true,
                    ledColor: k.habits,
                    onPressed: () => setState(() => _kind = kind),
                  ),
                ),
                if (kind == HabitKind.boolean)
                  const SizedBox(width: KonsolSpacing.s),
              ],
            ],
          ),
          if (isCount) ...[
            const SizedBox(height: KonsolSpacing.m),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _target,
                    keyboardType: number,
                    decoration: InputDecoration(labelText: l10n.habitTarget),
                  ),
                ),
                const SizedBox(width: KonsolSpacing.m),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _step,
                    keyboardType: number,
                    decoration: InputDecoration(labelText: l10n.habitStep),
                  ),
                ),
              ],
            ),
            const SizedBox(height: KonsolSpacing.m),
            TextField(
              controller: _unit,
              decoration: InputDecoration(
                labelText: l10n.habitUnit,
                hintText: l10n.habitUnitHint,
              ),
            ),
          ],
          const SizedBox(height: KonsolSpacing.l),
          KonsolKey(
            label: l10n.save,
            style: KonsolKeyStyle.accent,
            expand: true,
            height: 48,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
