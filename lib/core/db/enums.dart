// Veritabanında metin olarak saklanan enum'lar (textEnum).
// Not: Değerlerin adlarını değiştirme — DB'de ad olarak duruyorlar.
// Yeni değer eklemek sorun değil.

enum GoalType {
  calories,
  proteinG,
  carbsG,
  fatG,
  waterMl,
  sleepMinutes,
  targetWeightKg,
  workoutDays, // haftanın günleri, bit maskesi (Pzt = 1, Sal = 2, Çar = 4 ...)
}

/// Hedefin geçerli olduğu gün türü (antrenman gününe göre beslenme için).
enum DayType { all, training, rest }

/// Tema tercihi (Ayarlar). system → telefonun açık/koyu ayarı.
enum ThemePreference { system, light, dark }

// ---------- Antrenman ----------

/// Egzersizin ana kas grubu (kütüphane filtresi).
enum MuscleGroup {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  forearms,
  abs,
  quads,
  hamstrings,
  glutes,
  adductors,
  calves,
  fullBody,
  cardio,
}

enum Equipment {
  barbell,
  dumbbell,
  machine,
  cable,
  kettlebell,
  ezBar,
  smithMachine,
  band,
  none, // ekipmansız / vücut ağırlığı
  other,
}

/// Bir sette ne kaydedileceği. Ağırlık her türde isteğe bağlı eklenebilir
/// (ör. ağırlıklı barfiks, dambılla farmer's walk).
enum ExerciseTracking {
  weightReps, // ağırlık × tekrar
  reps, // vücut ağırlığı × tekrar
  duration, // süre (plank)
  distanceDuration, // mesafe + süre (koşu)
}

// ---------- Vücut ölçüleri (v4) ----------

/// Kaydedilen ölçü türü. Saklama birimi: weight → kg, bodyFat → %,
/// diğerleri → cm.
enum BodyMetric {
  weight,
  waist,
  chest,
  arm,
  hip,
  bodyFat,
  neck,
  thigh,
  shoulder,
}

// ---------- Alışkanlıklar (v4) ----------

/// boolean → yapıldı / yapılmadı (değer 1 / 0).
/// count → sayısal, günlük hedefe karşı (ör. 20 sayfa).
enum HabitKind { boolean, count }

// ---------- Beslenme (v5) ----------

/// basic → temel besin (USDA), dish → tariften hesaplanan yemek.
enum FoodKind { basic, dish }

/// seed → hazır liste, user → kullanıcının eklediği, api → ileride (barkod).
enum FoodSource { seed, user, api }

/// Öğün. sahur / iftar oruç modu için (sonrası-1).
enum MealType { breakfast, lunch, dinner, snack, sahur, iftar }

// ---------- Günlük motivasyon (v6) ----------

/// Bugün sekmesindeki günün kartının türü (bkz. claude/motivasyon-icerigi.md).
enum MotivationCardType { quote, challenge, fact, data, lookback, celebration }
