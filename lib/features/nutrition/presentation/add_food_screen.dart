import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/enums.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/data/settings_providers.dart';
import '../data/nutrition_models.dart';
import '../data/nutrition_providers.dart';
import 'nutrition_format.dart';
import 'nutrition_sheets.dart';
import 'portion_sheet.dart';

/// Besin arama + ekleme. Eklenen her besin [meal]'e (sheet'te değiştirilebilir)
/// yazılır; ekran açık kalır, art arda eklenebilir.
class AddFoodScreen extends ConsumerStatefulWidget {
  const AddFoodScreen({super.key, required this.meal});

  final MealType meal;

  /// Listede en fazla bu kadar sonuç gösterilir.
  static const maxResults = 80;

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> {
  String _query = '';
  FoodFilter _filter = FoodFilter.all;

  Future<void> _open(FoodItem food) async {
    final l10n = AppLocalizations.of(context);
    final added =
        await showPortionSheet(context, food: food, meal: widget.meal);
    if (added == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.nutritionAdded(food.name))));
    }
  }

  Future<void> _createCustom() async {
    final food = await showCustomFoodSheet(context,
        name: _query.trim().isEmpty ? null : _query.trim());
    if (food != null && mounted) await _open(food);
  }

  Future<void> _confirmArchive(FoodItem f) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.nutritionArchiveQuestion(f.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(nutritionRepositoryProvider).archiveFood(f.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final code = locale.languageCode;
    final k = context.konsol;
    final units = ref.watch(unitSystemProvider);
    final foods = ref.watch(foodListProvider(code, portionRegion(code, units)));

    final filters = [
      (FoodFilter.all, l10n.filterAll),
      (FoodFilter.dishes, l10n.nutritionFilterDishes),
      (FoodFilter.basics, l10n.nutritionFilterBasics),
      (FoodFilter.fit, l10n.nutritionFilterFit),
      (FoodFilter.mine, l10n.nutritionFilterMine),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.nutritionAddFood} · ${mealLabel(l10n, widget.meal)}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(KonsolSpacing.screen,
                KonsolSpacing.s, KonsolSpacing.screen, KonsolSpacing.s),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.nutritionSearch,
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: KonsolSpacing.screenPadding,
            child: Row(
              children: [
                for (var i = 0; i < filters.length; i++) ...[
                  if (i > 0) const SizedBox(width: KonsolSpacing.s),
                  Expanded(
                    child: KonsolKey(
                      label: filters[i].$2,
                      expand: true,
                      selected: _filter == filters[i].$1,
                      showLed: true,
                      ledColor: k.nutrition,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      onPressed: () => setState(() => _filter = filters[i].$1),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: KonsolSpacing.s),
          Expanded(
            child: foods.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (all) {
                final items = searchFoods(all,
                    query: _query,
                    filter: _filter,
                    limit: AddFoodScreen.maxResults);
                return ListView.builder(
                  itemCount: items.length + 1,
                  itemBuilder: (context, i) {
                    if (i == items.length) {
                      return Padding(
                        padding: const EdgeInsets.all(KonsolSpacing.screen),
                        child: Column(
                          children: [
                            if (items.isEmpty) ...[
                              KonsolEmptyState(
                                color: k.nutrition,
                                title: l10n.nutritionNoResults,
                                message: l10n.nutritionNoResultsHint,
                              ),
                            ],
                            KonsolKey(
                              label: l10n.nutritionCreateCustom,
                              icon: Icons.add,
                              expand: true,
                              height: 48,
                              onPressed: _createCustom,
                            ),
                          ],
                        ),
                      );
                    }
                    final f = items[i];
                    return ListTile(
                      title: Text(f.name),
                      subtitle: Text(foodSubtitle(l10n, f, units, code)),
                      trailing: f.isCustom
                          ? Tooltip(
                              message: l10n.nutritionCustomFood,
                              child: const Icon(Icons.person_outline),
                            )
                          : null,
                      onTap: () => _open(f),
                      onLongPress: f.isCustom ? () => _confirmArchive(f) : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
