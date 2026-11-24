/// Hedef hesapları: saf Dart, veritabanından bağımsız.
library;

/// Hedef geçmişinden [day] günü geçerli değer. [history], effective_from'a
/// göre eskiden yeniye sıralı [(gün, değer)] listesidir. O gün için hedef
/// yoksa null.
double? goalValueOn(List<(String, double)> history, String day) {
  double? value;
  for (final (from, v) in history) {
    if (from.compareTo(day) > 0) break;
    value = v;
  }
  return value;
}

/// Zor günde hedef [scale] ile küçülür (ör. 0,5 → yarısı).
double scaledTarget(double target, {required bool easy, required double scale}) =>
    easy ? target * scale : target;

/// Değer hedefi tutturdu mu? Hedef 0 veya altındaysa herhangi bir kayıt yeter.
bool meetsTarget(double value, double target) =>
    target <= 0 ? value > 0 : value >= target - 1e-9;
