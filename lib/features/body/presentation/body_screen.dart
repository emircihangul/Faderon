import 'package:flutter/material.dart';

import '../../../core/widgets/tab_page.dart';
import '../../../l10n/app_localizations.dart';

class BodyScreen extends StatelessWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: AppLocalizations.of(context).tabBody,
      icon: Icons.monitor_weight_outlined,
    );
  }
}
