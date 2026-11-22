/// Veritabanında metin olarak saklanan enum'lar (textEnum).
/// Not: Değerlerin adlarını değiştirme — DB'de ad olarak duruyorlar.
/// Yeni değer eklemek sorun değil.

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
