import 'package:flutter/material.dart';

import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: AppLocalizations.of(context).tabToday,
      icon: Icons.today_outlined,
    );
  }
}
