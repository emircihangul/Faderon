// KonsolPanel — kanal paneli: başlık satırı (etiket + sağda bilgi) ve içerik.
//
//   KonsolPanel(title: 'CH3 · Su', trailing: 'Hedef 2.500 ml', child: ...)
//
// Başlık ve sağdaki yazı büyük harfe çevrilir ([konsolUpper]).

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';

class KonsolPanel extends StatelessWidget {
  const KonsolPanel({
    super.key,
    required this.title,
    this.trailing,
    this.trailingWidget,
    required this.child,
  });

  final String title;
  final String? trailing;

  /// [trailing] yerine özel içerik (LED + yazı gibi).
  final Widget? trailingWidget;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final locale = Localizations.localeOf(context);
    final label = KonsolText.label.copyWith(color: k.inkMuted);
    return Container(
      padding: const EdgeInsets.all(KonsolSpacing.m),
      decoration: BoxDecoration(
        color: k.panel,
        borderRadius: KonsolRadii.panelBr,
        border: Border.all(color: k.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  konsolUpper(title, locale),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: label,
                ),
              ),
              if (trailingWidget != null)
                trailingWidget!
              else if (trailing != null)
                Text(konsolUpper(trailing!, locale), style: label),
            ],
          ),
          const SizedBox(height: KonsolSpacing.s),
          child,
        ],
      ),
    );
  }
}
