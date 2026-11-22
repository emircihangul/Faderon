import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabPage(
      title: l10n.tabWorkout,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Antrenman başlatma + geçmiş bir sonraki adımda buraya gelecek.
          Card(
            child: ListTile(
              leading: const Icon(Icons.list_alt),
              title: Text(l10n.exerciseLibrary),
              subtitle: Text(l10n.exerciseLibrarySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.exerciseLibrary),
            ),
          ),
        ],
      ),
    );
  }
}
