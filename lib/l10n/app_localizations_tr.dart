// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Gym App';

  @override
  String get tabToday => 'Bugün';

  @override
  String get tabWorkout => 'Antrenman';

  @override
  String get tabNutrition => 'Beslenme';

  @override
  String get tabBody => 'Vücut';

  @override
  String get tabHabits => 'Alışkanlıklar';

  @override
  String get settings => 'Ayarlar';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get units => 'Birimler';

  @override
  String get unitsMetric => 'Metrik (kg, cm)';

  @override
  String get unitsImperial => 'İngiliz (lb, inç)';
}
