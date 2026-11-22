import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/data/settings_providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Sistem / Açık / Koyu — Ayarlar'dan.
      themeMode: ref.watch(appThemeModeProvider),
      routerConfig: ref.watch(routerProvider),
      // null → telefonun dili; ayarlardan seçilirse o dil.
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Telefon dili desteklenmiyorsa İngilizce.
      localeListResolutionCallback: (deviceLocales, supported) {
        for (final device in deviceLocales ?? const <Locale>[]) {
          for (final s in supported) {
            if (s.languageCode == device.languageCode) return s;
          }
        }
        return const Locale('en');
      },
    );
  }
}
