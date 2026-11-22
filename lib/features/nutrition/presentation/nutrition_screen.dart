import 'package:flutter/material.dart';

import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: AppLocalizations.of(context).tabNutrition,
      icon: Icons.restaurant_outlined,
    );
  }
}
