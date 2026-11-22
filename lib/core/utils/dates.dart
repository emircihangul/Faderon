/// Günlük veride kullanılan yerel gün anahtarı: 'YYYY-MM-DD'.
String dayKey(DateTime date) {
  final d = date.toLocal();
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Bugünün gün anahtarı.
String todayKey() => dayKey(DateTime.now());

/// 'YYYY-MM-DD' → yerel gece yarısı.
DateTime parseDayKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// Şu an, UTC epoch ms (zaman damgaları hep böyle saklanır).
int nowMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
