/// Arama için metni sadeleştirir: küçük harf, Türkçe karakterler ve aksanlar
/// Latin karşılığına ("Şınav" → "sinav"), tire/alt çizgi boşluğa.
/// Böylece "sinav", "şınav" ve "ŞINAV" aynı sonucu verir.
String foldForSearch(String input) {
  final buf = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(_fold[ch] ?? ch.toLowerCase());
  }
  return buf.toString();
}

/// [haystack] içinde [query]'nin her kelimesi geçiyor mu? (ikisi de katlanmış)
bool matchesAllWords(String haystack, String query) {
  for (final word in query.split(' ')) {
    if (word.isNotEmpty && !haystack.contains(word)) return false;
  }
  return true;
}

const _fold = {
  'İ': 'i', 'I': 'i', 'ı': 'i', 'Ş': 's', 'ş': 's', 'Ğ': 'g', 'ğ': 'g',
  'Ü': 'u', 'ü': 'u', 'Ö': 'o', 'ö': 'o', 'Ç': 'c', 'ç': 'c',
  'Â': 'a', 'â': 'a', 'Î': 'i', 'î': 'i', 'Û': 'u', 'û': 'u',
  'é': 'e', 'è': 'e', 'á': 'a', 'à': 'a', 'ñ': 'n',
  '-': ' ', '_': ' ', "'": '', '’': '',
};
