import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

/// Her sekmenin ortak iskeleti: başlık + sağ üstte ayarlar butonu.
/// [body] verilmezse "Yakında" yer tutucusu gösterilir.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title, this.body, this.icon});

  final String title;
  final Widget? body;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: body ??
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null)
                  Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 12),
                Text(l10n.comingSoon),
              ],
            ),
          ),
    );
  }
}
