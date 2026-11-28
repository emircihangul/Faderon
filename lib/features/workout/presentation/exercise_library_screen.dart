import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/enums.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../data/workout_models.dart';
import '../data/workout_providers.dart';
import 'workout_labels.dart';

/// Egzersiz kütüphanesi: arama, kas grubu filtresi, kendi egzersizini ekleme.
/// [pickMode] açıksa dokunulan egzersizin id'siyle geri döner
/// (antrenmana egzersiz eklerken kullanılacak).
class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key, this.pickMode = false});

  final bool pickMode;

  @override
  ConsumerState<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  String _query = '';
  MuscleGroup? _muscle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final exercises = ref.watch(exerciseListProvider(locale));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.exerciseLibrary)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustom,
        icon: const Icon(Icons.add),
        label: Text(l10n.newExercise),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchExercises,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _muscleChip(null, l10n.filterAll),
                for (final m in MuscleGroup.values)
                  _muscleChip(m, muscleLabel(l10n, m)),
              ],
            ),
          ),
          Expanded(
            child: exercises.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (all) {
                final items =
                    filterExercises(all, query: _query, muscle: _muscle);
                if (items.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: KonsolSpacing.screen),
                      child: KonsolEmptyState(
                        color: context.konsol.workout,
                        title: l10n.noExercisesFound,
                        message: l10n.exerciseSearchHint,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88), // FAB'ın altı
                  itemCount: items.length,
                  itemBuilder: (context, i) => _tile(l10n, items[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _muscleChip(MuscleGroup? m, String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(
          label: Text(label),
          selected: _muscle == m,
          onSelected: (_) => setState(() => _muscle = m),
        ),
      );

  Widget _tile(AppLocalizations l10n, ExerciseItem e) => ListTile(
        title: Text(e.name),
        subtitle: Text(
            '${muscleLabel(l10n, e.muscle)} · ${equipmentLabel(l10n, e.equipment)}'),
        trailing: e.isCustom
            ? Tooltip(
                message: l10n.customExercise,
                child: const Icon(Icons.person_outline),
              )
            : null,
        onTap: widget.pickMode ? () => context.pop(e.id) : null,
        onLongPress: e.isCustom ? () => _confirmArchive(l10n, e) : null,
      );

  Future<void> _addCustom() async {
    final created = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddExerciseSheet(),
    );
    // Seçim modundaysa yeni eklenen egzersizi hemen seç.
    if (created != null && widget.pickMode && mounted) context.pop(created);
  }

  Future<void> _confirmArchive(AppLocalizations l10n, ExerciseItem e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.archiveExerciseQuestion(e.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archive),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(workoutRepositoryProvider).archiveExercise(e.id);
    }
  }
}

/// Kendi egzersizini ekleme formu. Kaydedince yeni egzersizin id'siyle kapanır.
class _AddExerciseSheet extends ConsumerStatefulWidget {
  const _AddExerciseSheet();

  @override
  ConsumerState<_AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends ConsumerState<_AddExerciseSheet> {
  final _name = TextEditingController();
  MuscleGroup _muscle = MuscleGroup.chest;
  Equipment _equipment = Equipment.dumbbell;
  ExerciseTracking _tracking = ExerciseTracking.weightReps;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = await ref.read(workoutRepositoryProvider).addCustomExercise(
          name: _name.text,
          muscle: _muscle,
          equipment: _equipment,
          tracking: _tracking,
        );
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.newExercise, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.exerciseName,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<MuscleGroup>(
            initialValue: _muscle,
            decoration: InputDecoration(
                labelText: l10n.muscleGroup,
                border: const OutlineInputBorder()),
            items: [
              for (final m in MuscleGroup.values)
                DropdownMenuItem(value: m, child: Text(muscleLabel(l10n, m))),
            ],
            onChanged: (v) => setState(() => _muscle = v ?? _muscle),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Equipment>(
            initialValue: _equipment,
            decoration: InputDecoration(
                labelText: l10n.equipment, border: const OutlineInputBorder()),
            items: [
              for (final e in Equipment.values)
                DropdownMenuItem(value: e, child: Text(equipmentLabel(l10n, e))),
            ],
            onChanged: (v) => setState(() => _equipment = v ?? _equipment),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ExerciseTracking>(
            initialValue: _tracking,
            decoration: InputDecoration(
                labelText: l10n.trackingType,
                border: const OutlineInputBorder()),
            items: [
              for (final t in ExerciseTracking.values)
                DropdownMenuItem(value: t, child: Text(trackingLabel(l10n, t))),
            ],
            onChanged: (v) => setState(() => _tracking = v ?? _tracking),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
