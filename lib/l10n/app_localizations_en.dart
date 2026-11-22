// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Gym App';

  @override
  String get tabToday => 'Today';

  @override
  String get tabWorkout => 'Workout';

  @override
  String get tabNutrition => 'Nutrition';

  @override
  String get tabBody => 'Body';

  @override
  String get tabHabits => 'Habits';

  @override
  String get settings => 'Settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get units => 'Units';

  @override
  String get unitsMetric => 'Metric (kg, cm)';

  @override
  String get unitsImperial => 'Imperial (lb, in)';
}
