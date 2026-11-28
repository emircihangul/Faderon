// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Faderon';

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

  @override
  String get startWorkout => 'Antrenman başlat';

  @override
  String get continueWorkout => 'Antrenmana devam et';

  @override
  String get workoutInProgress => 'Devam eden antrenman';

  @override
  String get finishWorkout => 'Bitir';

  @override
  String get finishWorkoutQuestion => 'Antrenman bitirilsin mi?';

  @override
  String get discardWorkoutQuestion =>
      'Hiç set kaydetmedin. Bu antrenman silinsin mi?';

  @override
  String get discard => 'Sil';

  @override
  String get addExercise => 'Egzersiz ekle';

  @override
  String get logSet => 'Seti kaydet';

  @override
  String get undo => 'Geri al';

  @override
  String get removeExercise => 'Egzersizi çıkar';

  @override
  String removeExerciseQuestion(String name) {
    return '\"$name\" bu antrenmandan çıkarılsın mı? Setleri de silinir.';
  }

  @override
  String get emptyWorkout => 'Başlamak için bir egzersiz ekle';

  @override
  String get lastTime => 'Geçen sefer';

  @override
  String get firstTime => 'İlk kez';

  @override
  String get record => 'Rekor';

  @override
  String get newRecord => 'Yeni rekor';

  @override
  String get reps => 'Tekrar';

  @override
  String get repsWord => 'tekrar';

  @override
  String get duration => 'Süre';

  @override
  String get distance => 'Mesafe';

  @override
  String get rest => 'Dinlenme';

  @override
  String get restSkip => 'Atla';

  @override
  String get restDone => 'Dinlenme bitti';

  @override
  String get nextUp => 'Sıradaki';

  @override
  String get history => 'Geçmiş';

  @override
  String get noWorkoutsYet => 'Henüz antrenman yok. İlk antrenmanını başlat!';

  @override
  String setsCount(int count) {
    return '$count set';
  }

  @override
  String exercisesCount(int count) {
    return '$count egzersiz';
  }

  @override
  String get deleteWorkout => 'Antrenmanı sil';

  @override
  String get deleteWorkoutQuestion => 'Bu antrenman silinsin mi?';

  @override
  String get staleWorkoutTitle => 'Antrenmanı bitirmeyi unuttun mu?';

  @override
  String staleWorkoutBody(String start, String end) {
    return '$start tarihinde başlayan antrenman hâlâ açık. Son setin saatiyle ($end) bitirelim mi?';
  }

  @override
  String staleWorkoutEmptyBody(String start) {
    return '$start tarihinde başlayan antrenman hâlâ açık ve hiç set yok. Silelim mi?';
  }

  @override
  String get staleWorkoutFinish => 'Son setle bitir';

  @override
  String get staleWorkoutKeep => 'Devam ediyor';

  @override
  String get volume => 'Hacim';

  @override
  String get unitSec => 'sn';

  @override
  String get unitMin => 'dk';

  @override
  String get bodyMetricWeight => 'Kilo';

  @override
  String get bodyMetricWaist => 'Bel';

  @override
  String get bodyMetricChest => 'Göğüs';

  @override
  String get bodyMetricArm => 'Kol';

  @override
  String get bodyMetricHip => 'Kalça';

  @override
  String get bodyMetricBodyFat => 'Yağ';

  @override
  String get bodyMetricNeck => 'Boyun';

  @override
  String get bodyMetricThigh => 'Bacak';

  @override
  String get bodyMetricShoulder => 'Omuz';

  @override
  String get bodySelectMetric => 'Ölçü seç';

  @override
  String get bodyLastChange => 'Son kayıt · fark';

  @override
  String bodyLastEntries(int count) {
    return 'Son $count kayıt';
  }

  @override
  String get bodyNoEntries => 'Henüz kayıt yok. Düğmeyi ayarla ve kaydet.';

  @override
  String get bodyChange => 'Fark';

  @override
  String get bodyLogged => 'Kayıtlı';

  @override
  String get bodyFirstEntry => 'İlk kayıt';

  @override
  String get bodyLast => 'Son';

  @override
  String get bodyGoal => 'Hedef';

  @override
  String get bodyToGo => 'Kalan';

  @override
  String get bodySaved => 'Kaydedildi';

  @override
  String get bodyUndone => 'Geri alındı';

  @override
  String decreaseBy(String value) {
    return '$value azalt';
  }

  @override
  String increaseBy(String value) {
    return '$value artır';
  }

  @override
  String get water => 'Su';

  @override
  String waterGoal(String value) {
    return 'Hedef $value ml';
  }

  @override
  String waterLeft(String value) {
    return 'Kalan $value ml';
  }

  @override
  String get waterReached => 'Su hedefi tamam';

  @override
  String get waterGlass => 'Bardak';

  @override
  String get waterCan => 'Kutu';

  @override
  String get waterBottle => 'Şişe';

  @override
  String addWaterAmount(String value) {
    return '$value ml ekle';
  }

  @override
  String get undoWater => 'Son su kaydını geri al';

  @override
  String streakDays(int count) {
    return 'Seri $count gün';
  }

  @override
  String streakShort(int count) {
    return 'Seri $count';
  }

  @override
  String get easyDay => 'Zor gün';

  @override
  String easyDayOn(int percent) {
    return 'Zor gün · hedefler %$percent · seri korunur';
  }

  @override
  String easyDayLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu ay $count zor gün hakkın kaldı',
      zero: 'Bu ay zor gün hakkın kalmadı',
    );
    return '$_temp0';
  }

  @override
  String get easyDayLimit => 'Bu ayki zor gün haklarını kullandın';

  @override
  String get habits => 'Alışkanlıklar';

  @override
  String get habitsLast7 => 'Son 7 gün · seri';

  @override
  String get habitsEmpty => 'Henüz alışkanlık yok. İlkini ekle.';

  @override
  String get habitDo => 'Yap';

  @override
  String get habitDone => 'Yapıldı';

  @override
  String get addHabit => 'Alışkanlık ekle';

  @override
  String get habitName => 'Ad';

  @override
  String get habitNameHint => 'ör. Vitamin, Kitap';

  @override
  String get habitKindCheck => 'Evet / hayır';

  @override
  String get habitKindCount => 'Sayı';

  @override
  String get habitTarget => 'Günlük hedef';

  @override
  String get habitUnit => 'Birim (isteğe bağlı)';

  @override
  String get habitUnitHint => 'ör. sayfa';

  @override
  String get habitStep => 'Adım';

  @override
  String get habitInvalid => 'Bir ad ve 0\'dan büyük bir hedef gir.';

  @override
  String get removeHabit => 'Alışkanlığı kaldır';

  @override
  String removeHabitQuestion(String name) {
    return '\"$name\" kaldırılsın mı? Geçmiş kayıtları silinmez.';
  }

  @override
  String get remove => 'Kaldır';

  @override
  String get sleep => 'Uyku';

  @override
  String get sleepLastNight => 'Dün gece';

  @override
  String get sleepNoEntry => 'Dün gece için henüz kayıt yok';

  @override
  String get sleepLog => 'Uyku kaydı';

  @override
  String get bedTime => 'Yatış';

  @override
  String get wakeTime => 'Kalkış';

  @override
  String get sleepEarlier => '15 dakika geri';

  @override
  String get sleepLater => '15 dakika ileri';

  @override
  String get sleepQuality => 'Kalite · isteğe bağlı';

  @override
  String get sleepQuality1 => 'Kötü';

  @override
  String get sleepQuality2 => 'Zayıf';

  @override
  String get sleepQuality3 => 'Orta';

  @override
  String get sleepQuality4 => 'İyi';

  @override
  String get sleepQuality5 => 'Çok iyi';

  @override
  String sleepGoal(String value) {
    return 'Hedef $value';
  }

  @override
  String get sleepLast7 => 'Son 7 gece';

  @override
  String sleepAverage(String value) {
    return 'Ort. $value';
  }

  @override
  String sleepWakeDay(String value) {
    return 'Kalkış günü $value';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '${h}s ${m}dk';
  }

  @override
  String get deleteEntry => 'Kaydı sil';

  @override
  String get saved => 'Kaydedildi';

  @override
  String get nutritionCalories => 'Kalori';

  @override
  String get nutritionMacros => 'Makrolar';

  @override
  String get nutritionProtein => 'Protein';

  @override
  String get nutritionCarbs => 'Karbonhidrat';

  @override
  String get nutritionFat => 'Yağ';

  @override
  String get nutritionProteinShort => 'P';

  @override
  String get nutritionCarbsShort => 'K';

  @override
  String get nutritionFatShort => 'Y';

  @override
  String nutritionRemaining(String kcal) {
    return 'Kalan $kcal kcal';
  }

  @override
  String nutritionOver(String kcal) {
    return 'Hedef aşıldı +$kcal kcal';
  }

  @override
  String nutritionGoalKcal(String kcal) {
    return 'Hedef $kcal kcal';
  }

  @override
  String get nutritionGoals => 'Hedefler';

  @override
  String get nutritionGoalsTitle => 'Günlük hedefler';

  @override
  String get nutritionGoalsDefault =>
      'Bunlar varsayılan hedefler. Kendi hedefini Hedefler tuşundan gir.';

  @override
  String nutritionGoalsMacroSum(String kcal) {
    return 'Makrolar toplam $kcal kcal ediyor';
  }

  @override
  String get nutritionGoalsInvalid =>
      'Kalori 800–8000, makrolar 0–1000 g arasında olmalı.';

  @override
  String get nutritionLast => 'Son';

  @override
  String get mealBreakfast => 'Kahvaltı';

  @override
  String get mealLunch => 'Öğle yemeği';

  @override
  String get mealDinner => 'Akşam yemeği';

  @override
  String get mealSnack => 'Ara öğün';

  @override
  String get mealSahur => 'Sahur';

  @override
  String get mealIftar => 'İftar';

  @override
  String get mealBreakfastShort => 'Kahv';

  @override
  String get mealLunchShort => 'Öğle';

  @override
  String get mealDinnerShort => 'Akşam';

  @override
  String get mealSnackShort => 'Ara';

  @override
  String get nutritionFrequent => 'Sık kullanılanlar';

  @override
  String get nutritionFrequentEmpty =>
      'Eklediğin besinler burada görünür. Tekrar eklemek için pada dokun, miktarı değiştirmek için basılı tut.';

  @override
  String get nutritionAddFood => 'Besin ekle';

  @override
  String get nutritionAdd => 'Ekle';

  @override
  String nutritionAdded(String name) {
    return 'Eklendi: $name';
  }

  @override
  String get nutritionUndone => 'Geri alındı';

  @override
  String get nutritionUndoLast => 'Son kaydı geri al';

  @override
  String get nutritionNoEntries => 'Bugün henüz kayıt yok.';

  @override
  String get nutritionSearch => 'Besin ara';

  @override
  String get nutritionFilterDishes => 'Yemek';

  @override
  String get nutritionFilterBasics => 'Temel';

  @override
  String get nutritionFilterFit => 'Fit';

  @override
  String get nutritionFilterMine => 'Benim';

  @override
  String get nutritionNoResults => 'Besin bulunamadı';

  @override
  String get nutritionCreateCustom => 'Kendi besinini ekle';

  @override
  String get nutritionCustomFood => 'Kendi besinin';

  @override
  String get nutritionFoodName => 'Besin adı';

  @override
  String get nutritionPer100g => '100 g için değerler';

  @override
  String get nutritionServingGrams => '1 porsiyon (isteğe bağlı)';

  @override
  String get nutritionServing => 'porsiyon';

  @override
  String get nutritionInvalidFood => 'Adı ve 100 g değerlerini kontrol et.';

  @override
  String nutritionArchiveQuestion(String name) {
    return '\"$name\" besinlerinden kaldırılsın mı? Geçmiş kayıtlar kalır.';
  }

  @override
  String get nutritionByWeight => 'Tartarak';

  @override
  String get nutritionLess => 'Azalt';

  @override
  String get nutritionMore => 'Artır';

  @override
  String get nutritionApprox => 'yaklaşık değer';

  @override
  String get nutritionMoveTo => 'Öğünü değiştir';

  @override
  String get todayMix => 'Bugünün miksi';

  @override
  String get todayBalance => 'Denge';

  @override
  String get todayBalanceHint => '4 kanalın ortalaması';

  @override
  String get todayWorkoutDone => 'Yapıldı';

  @override
  String get todayWorkoutActive => 'Sürüyor';

  @override
  String get todayWorkoutNone => 'Henüz yok';

  @override
  String todayOpenChannel(String name) {
    return '$name sekmesini aç';
  }

  @override
  String get motivationTitle => 'Günün kartı';

  @override
  String get motivationQuote => 'Söz';

  @override
  String get motivationChallenge => 'Mini meydan okuma';

  @override
  String get motivationFact => 'Bilgi';

  @override
  String get motivationData => 'Senin verinden';

  @override
  String get motivationLookback => 'Geçmişe bakış';

  @override
  String get motivationCelebration => 'Kutlama';

  @override
  String get challengeComplete => 'Tamamla';

  @override
  String get challengeCompleted => 'Tamamlandı';

  @override
  String get challengeEasy => 'Kolay';

  @override
  String get challengeMedium => 'Orta';

  @override
  String get factNote => 'Genel bilgidir, tıbbi tavsiye değildir.';

  @override
  String get emptyNoSignal => 'Sinyal yok';

  @override
  String get exerciseSearchHint =>
      'Başka bir kelime dene ya da aşağıdaki tuşla kendi egzersizini ekle.';

  @override
  String get nutritionFrequentEmptyTitle => 'Henüz pad yok';

  @override
  String get nutritionNoResultsHint =>
      'Farklı bir yazım dene ya da aşağıdan kendi besinini oluştur.';

  @override
  String get settingsProfileGoals => 'Profil ve hedefler';

  @override
  String settingsHello(String name) {
    return 'Merhaba, $name';
  }

  @override
  String get unitsMetricKey => 'KG · CM';

  @override
  String get unitsImperialKey => 'LB · IN';

  @override
  String get edit => 'Düzenle';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String settingsVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get settingsAboutBody =>
      'Antrenman, beslenme, su, alışkanlıklar ve vücut ölçüleri tek konsolda. Her şey telefonunda kalır; hesap ve internet gerekmez.';

  @override
  String get settingsDataSource =>
      'Besin değerleri: USDA FoodData Central (SR Legacy, CC0 kamu malı). Yemekler tariften hesaplandı.';

  @override
  String get settingsFonts =>
      'Yazı tipleri: Geist ve Geist Mono (SIL Open Font License 1.1).';

  @override
  String get settingsDisclaimer => 'Bu uygulama tıbbi tavsiye vermez.';

  @override
  String get settingsLicenses => 'Lisanslar';

  @override
  String get profileSection => 'Profil';

  @override
  String get profileName => 'Adın';

  @override
  String get profileOptional => 'İsteğe bağlı';

  @override
  String get profileBirthYear => 'Doğum yılı';

  @override
  String get profileHeight => 'Boy';

  @override
  String get profileCurrentWeight => 'Şimdiki kilo';

  @override
  String get profileCurrentWeightHint => 'İlk tartı kaydın olarak eklenir';

  @override
  String get profileInvalid =>
      'Bazı değerler hatalı görünüyor. Boyu, kiloyu ve doğum yılını kontrol et.';

  @override
  String get goalsDaily => 'Günlük hedefler';

  @override
  String get goalTargetWeight => 'Hedef kilo';

  @override
  String get goalTargetWeightHint => 'Hedef yoksa boş bırak';

  @override
  String get goalsCalories => 'Kalori ve makrolar';

  @override
  String get goalsCaloriesNote =>
      'Kalori ve makro hedefleri Beslenme sekmesindeki HEDEFLER tuşunda.';

  @override
  String get goalsOpenNutrition => 'Beslenme\'ye git';

  @override
  String get goalsFromToday =>
      'Yeni hedefler bugünden itibaren geçerli. Geçmiş günler eski hedefleriyle kalır.';

  @override
  String get easyDayInfo => 'Seri korunur';

  @override
  String get easyDayScaleLabel => 'Zor günde hedefler şuna iner';

  @override
  String get easyDayPerMonthLabel => 'Aylık zor gün hakkı';

  @override
  String easyDaysPerMonthValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ayda $count',
      zero: 'Yok',
    );
    return '$_temp0';
  }

  @override
  String welcomeStep(int step, int total) {
    return 'Adım $step/$total';
  }

  @override
  String get welcomeSkip => 'Atla';

  @override
  String get welcomeBack => 'Geri';

  @override
  String get welcomeNext => 'İleri';

  @override
  String get welcomeStart => 'Başla';

  @override
  String get welcomeTitle => 'Sağlığını miksle.';

  @override
  String get welcomeBody =>
      'Tek konsolda beş kanal: antrenman, beslenme, su, alışkanlıklar ve vücut. Her gün sürgüleri biraz yukarı it. Her şey telefonunda kalır.';

  @override
  String get welcomeReady => 'Hazır';

  @override
  String get welcomeProfileTitle => 'Seni tanıyalım';

  @override
  String get welcomeProfileBody =>
      'Hepsi isteğe bağlı. Sonra Ayarlar\'dan değiştirebilirsin.';

  @override
  String get welcomeGoalsTitle => 'Günlük hedeflerin';

  @override
  String get welcomeGoalsBody =>
      'Bugün sekmesindeki kanallar bu hedeflere göre dolar. Kaloriyi sonra Beslenme sekmesinde ayarlarsın.';

  @override
  String get channelHabitsShort => 'Rutin';

  @override
  String fieldRange(String min, String max) {
    return '$min–$max arası';
  }
}
