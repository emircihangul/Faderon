import 'package:flutter/material.dart';

import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: AppLocalizations.of(context).tabWorkout,
      icon: Icons.fitness_center,
    );
  }
}
