import 'package:flutter/material.dart';

import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: AppLocalizations.of(context).tabHabits,
      icon: Icons.water_drop_outlined,
    );
  }
}
