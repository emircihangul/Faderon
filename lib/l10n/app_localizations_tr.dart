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

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get exerciseLibrary => 'Egzersiz kütüphanesi';

  @override
  String get exerciseLibrarySubtitle =>
      'Egzersizlere göz at veya kendi egzersizini ekle';

  @override
  String get searchExercises => 'Egzersiz ara';

  @override
  String get filterAll => 'Tümü';

  @override
  String get noExercisesFound => 'Egzersiz bulunamadı';

  @override
  String get newExercise => 'Yeni egzersiz';

  @override
  String get customExercise => 'Kendi egzersizin';

  @override
  String get exerciseName => 'Egzersiz adı';

  @override
  String get muscleGroup => 'Kas grubu';

  @override
  String get equipment => 'Ekipman';

  @override
  String get trackingType => 'Ne kaydedilecek';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get archive => 'Arşivle';

  @override
  String archiveExerciseQuestion(String name) {
    return '\"$name\" arşivlensin mi? Geçmiş antrenmanlarında kalmaya devam eder.';
  }

  @override
  String get muscleChest => 'Göğüs';

  @override
  String get muscleBack => 'Sırt';

  @override
  String get muscleShoulders => 'Omuz';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleForearms => 'Ön kol';

  @override
  String get muscleAbs => 'Karın';

  @override
  String get muscleQuads => 'Ön bacak';

  @override
  String get muscleHamstrings => 'Arka bacak';

  @override
  String get muscleGlutes => 'Kalça';

  @override
  String get muscleAdductors => 'İç bacak';

  @override
  String get muscleCalves => 'Baldır';

  @override
  String get muscleFullBody => 'Tüm vücut';

  @override
  String get muscleCardio => 'Kardiyo';

  @override
  String get equipmentBarbell => 'Halter';

  @override
  String get equipmentDumbbell => 'Dambıl';

  @override
  String get equipmentMachine => 'Makine';

  @override
  String get equipmentCable => 'Kablo';

  @override
  String get equipmentKettlebell => 'Kettlebell';

  @override
  String get equipmentEzBar => 'EZ bar';

  @override
  String get equipmentSmithMachine => 'Smith makinesi';

  @override
  String get equipmentBand => 'Direnç bandı';

  @override
  String get equipmentNone => 'Ekipmansız';

  @override
  String get equipmentOther => 'Diğer';

  @override
  String get trackingWeightReps => 'Ağırlık × tekrar';

  @override
  String get trackingReps => 'Tekrar (vücut ağırlığı)';

  @override
  String get trackingDuration => 'Süre';

  @override
  String get trackingDistanceDuration => 'Mesafe + süre';
}
