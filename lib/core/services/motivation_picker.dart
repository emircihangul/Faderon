/// Günlük motivasyon kartının seçimi: saf Dart, veritabanından bağımsız.
///
/// Kurallar (claude/motivasyon-icerigi.md):
/// - Günde bir kart; seçim gün anahtarından üretilen tohumla yapılır.
/// - O gün kutlanacak bir kilometre taşı varsa kart her zaman kutlamadır.
/// - Son 30 günde gösterilen id tekrar çıkmaz (id dilden bağımsız).
/// - Veri gerektiren şablonlar `min` koşulunu sağlamıyorsa atlanır.
/// - Zor günde sadece `gentle` sözler ve `hard_day_ok` meydan okumalar.
library;

import 'dart:convert';
import 'dart:math';

import '../db/enums.dart';

// ---------------------------------------------------------------------------
// İçerik
// ---------------------------------------------------------------------------

class MotivationQuote {
  const MotivationQuote({
    required this.id,
    required this.tone,
    required this.topic,
    required this.text,
  });

  factory MotivationQuote.fromJson(Map<String, dynamic> j) => MotivationQuote(
        id: j['id'] as String,
        tone: j['tone'] as String,
        topic: j['topic'] as String,
        text: j['text'] as String,
      );

  final String id;

  /// push | neutral | gentle
  final String tone;
  final String topic;
  final String text;

  bool get isGentle => tone == 'gentle';
}

class MotivationChallenge {
  const MotivationChallenge({
    required this.id,
    required this.area,
    required this.effort,
    required this.hardDayOk,
    required this.title,
    required this.detail,
  });

  factory MotivationChallenge.fromJson(Map<String, dynamic> j) =>
      MotivationChallenge(
        id: j['id'] as String,
        area: j['area'] as String,
        effort: j['effort'] as String,
        hardDayOk: j['hard_day_ok'] as bool? ?? false,
        title: j['title'] as String,
        detail: j['detail'] as String,
      );

  final String id;
  final String area;

  /// easy | medium
  final String effort;
  final bool hardDayOk;
  final String title;
  final String detail;
}

class MotivationFact {
  const MotivationFact({
    required this.id,
    required this.topic,
    required this.title,
    required this.text,
    required this.source,
    this.year,
  });

  factory MotivationFact.fromJson(Map<String, dynamic> j) => MotivationFact(
        id: j['id'] as String,
        topic: j['topic'] as String,
        title: j['title'] as String,
        text: j['text'] as String,
        source: j['source'] as String,
        year: (j['year'] as num?)?.toInt(),
      );

  final String id;
  final String topic;
  final String title;
  final String text;
  final String source;
  final int? year;
}

enum TemplateKind { data, lookback, celebration }

class MotivationTemplate {
  const MotivationTemplate({
    required this.id,
    required this.kind,
    required this.text,
    this.min = const {},
    this.at,
  });

  factory MotivationTemplate.fromJson(Map<String, dynamic> j) =>
      MotivationTemplate(
        id: j['id'] as String,
        kind: TemplateKind.values.byName(j['kind'] as String),
        text: j['text'] as String,
        min: {
          for (final e
              in ((j['min'] as Map?) ?? const {}).cast<String, num>().entries)
            e.key: e.value,
        },
        at: (j['at'] as List?)?.map((e) => (e as num).toInt()).toList()
          ?..sort(),
      );

  final String id;
  final TemplateKind kind;

  /// Yer tutuculu metin: "Su hedefini {n} gündür üst üste tutturuyorsun."
  final String text;

  /// Yer tutucu bu değerin altındaysa kart çıkmaz.
  final Map<String, num> min;

  /// Kutlamalar: sadece bu kilometre taşlarında (küçükten büyüğe).
  final List<int>? at;
}

/// Bir dilin tüm motivasyon içeriği.
class MotivationContent {
  MotivationContent({
    required this.lang,
    required this.quotes,
    required this.challenges,
    required this.facts,
    required this.templates,
  })  : _quotes = {for (final q in quotes) q.id: q},
        _challenges = {for (final c in challenges) c.id: c},
        _facts = {for (final f in facts) f.id: f},
        _templates = {for (final t in templates) t.id: t};

  /// Dört JSON dosyasının içeriğinden (`{"version", "lang", "items": [...]}`).
  factory MotivationContent.fromJsonStrings({
    required String lang,
    required String quotes,
    required String challenges,
    required String facts,
    required String templates,
  }) {
    List<Map<String, dynamic>> items(String json) =>
        ((jsonDecode(json) as Map<String, dynamic>)['items'] as List)
            .cast<Map<String, dynamic>>();
    return MotivationContent(
      lang: lang,
      quotes: items(quotes).map(MotivationQuote.fromJson).toList(),
      challenges: items(challenges).map(MotivationChallenge.fromJson).toList(),
      facts: items(facts).map(MotivationFact.fromJson).toList(),
      templates: items(templates).map(MotivationTemplate.fromJson).toList(),
    );
  }

  final String lang;
  final List<MotivationQuote> quotes;
  final List<MotivationChallenge> challenges;
  final List<MotivationFact> facts;
  final List<MotivationTemplate> templates;

  final Map<String, MotivationQuote> _quotes;
  final Map<String, MotivationChallenge> _challenges;
  final Map<String, MotivationFact> _facts;
  final Map<String, MotivationTemplate> _templates;

  MotivationQuote? quote(String id) => _quotes[id];
  MotivationChallenge? challenge(String id) => _challenges[id];
  MotivationFact? fact(String id) => _facts[id];
  MotivationTemplate? template(String id) => _templates[id];
}

// ---------------------------------------------------------------------------
// Şablon değerleri
// ---------------------------------------------------------------------------

/// Şablondaki bir yer tutucunun ham değeri. Dile ve birime göre biçimleme
/// ekranda yapılır; böylece dil değişse de kart doğru görünür.
sealed class MotivationParam {
  const MotivationParam();

  /// `min` / `at` karşılaştırması için sayı (yoksa null).
  num? get number;

  Map<String, Object> toJson();

  static MotivationParam? fromJson(Object? json) {
    if (json is! Map) return null;
    return switch ((json['t'], json['v'])) {
      ('n', final num v) => CountParam(v.toInt()),
      ('s', final String v) => TextParam(v),
      ('kg', final num v) => WeightParam(v.toDouble()),
      ('min', final num v) => MinutesParam(v.toInt()),
      ('ex', final String v) => ExerciseParam(v),
      _ => null,
    };
  }
}

/// Sayı: gün, antrenman, öğün sayısı.
class CountParam extends MotivationParam {
  const CountParam(this.value);
  final int value;
  @override
  num get number => value;
  @override
  Map<String, Object> toJson() => {'t': 'n', 'v': value};
  @override
  bool operator ==(Object other) => other is CountParam && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Kullanıcının yazdığı metin (alışkanlık adı; çevrilmez).
class TextParam extends MotivationParam {
  const TextParam(this.value);
  final String value;
  @override
  num? get number => null;
  @override
  Map<String, Object> toJson() => {'t': 's', 'v': value};
  @override
  bool operator ==(Object other) => other is TextParam && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// Ağırlık, kg (ekranda kg / lb).
class WeightParam extends MotivationParam {
  const WeightParam(this.kg);
  final double kg;
  @override
  num get number => kg;
  @override
  Map<String, Object> toJson() => {'t': 'kg', 'v': kg};
  @override
  bool operator ==(Object other) => other is WeightParam && other.kg == kg;
  @override
  int get hashCode => kg.hashCode;
}

/// Süre, dakika (ekranda "7 sa 20 dk").
class MinutesParam extends MotivationParam {
  const MinutesParam(this.minutes);
  final int minutes;
  @override
  num get number => minutes;
  @override
  Map<String, Object> toJson() => {'t': 'min', 'v': minutes};
  @override
  bool operator ==(Object other) =>
      other is MinutesParam && other.minutes == minutes;
  @override
  int get hashCode => minutes.hashCode;
}

/// Egzersiz id'si; adı seçili dilde çözülür.
class ExerciseParam extends MotivationParam {
  const ExerciseParam(this.exerciseId);
  final String exerciseId;
  @override
  num? get number => null;
  @override
  Map<String, Object> toJson() => {'t': 'ex', 'v': exerciseId};
  @override
  bool operator ==(Object other) =>
      other is ExerciseParam && other.exerciseId == exerciseId;
  @override
  int get hashCode => exerciseId.hashCode;
}

String encodeParams(Map<String, MotivationParam> params) =>
    jsonEncode({for (final e in params.entries) e.key: e.value.toJson()});

Map<String, MotivationParam> decodeParams(String? json) {
  if (json == null || json.isEmpty) return const {};
  final map = jsonDecode(json);
  if (map is! Map) return const {};
  final out = <String, MotivationParam>{};
  map.forEach((k, v) {
    final p = MotivationParam.fromJson(v);
    if (p != null) out[k as String] = p;
  });
  return out;
}

/// `{n}` gibi yer tutucuları [values] ile doldurur; bilinmeyenler kalır.
String fillTemplate(String text, Map<String, String> values) =>
    text.replaceAllMapped(
        RegExp(r'\{(\w+)\}'), (m) => values[m.group(1)!] ?? m.group(0)!);

// ---------------------------------------------------------------------------
// Seçim
// ---------------------------------------------------------------------------

/// Kullanıcının verisinden çıkan bir şablon adayı.
class MotivationSignal {
  const MotivationSignal(this.templateId,
      [this.params = const {}, this.milestoneKey]);

  final String templateId;
  final Map<String, MotivationParam> params;

  /// Kutlamalar: bir kez gösterilsin diye anahtar (verilmezse şablon id'si).
  /// `at` olan şablonlarda sonuna `:<kilometre taşı>` eklenir.
  final String? milestoneKey;

  @override
  String toString() => 'MotivationSignal($templateId, $params, $milestoneKey)';
}

class MotivationPick {
  const MotivationPick({
    required this.type,
    required this.contentId,
    this.params = const {},
    this.milestones = const [],
  });

  final MotivationCardType type;
  final String contentId;
  final Map<String, MotivationParam> params;

  /// Kart gösterilince kaydedilecek kutlama anahtarları.
  final List<String> milestones;

  @override
  String toString() => 'MotivationPick($type, $contentId, $params, $milestones)';
}

/// Gün anahtarından tohum (FNV-1a, 32 bit): her cihazda aynı.
int motivationSeed(String day) {
  var h = 0x811c9dc5;
  for (final c in utf8.encode('motivation:$day')) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

/// Şablonun `min` koşulları sağlanıyor mu?
bool meetsTemplateMin(
    MotivationTemplate t, Map<String, MotivationParam> params) {
  for (final e in t.min.entries) {
    final n = params[e.key]?.number;
    if (n == null || n < e.value) return false;
  }
  return true;
}

/// Kart zor güne uygun mu (zor gün sonradan açılırsa kart değiştirilir).
bool suitsEasyDay(MotivationCardType type, String contentId,
    MotivationContent content) {
  return switch (type) {
    MotivationCardType.quote => content.quote(contentId)?.isGentle ?? false,
    MotivationCardType.challenge =>
      content.challenge(contentId)?.hardDayOk ?? false,
    _ => true,
  };
}

/// Kart türlerinin ağırlıkları (normal gün / zor gün).
const _weights = {
  MotivationCardType.quote: (3, 4),
  MotivationCardType.challenge: (2, 1),
  MotivationCardType.fact: (2, 1),
  MotivationCardType.data: (3, 1),
  MotivationCardType.lookback: (2, 1),
};

/// O günün kartını seçer. İçerik tamamen boşsa null.
///
/// [recentIds]: son 30 günde gösterilen içerik id'leri (bugün hariç).
/// [achievedMilestones]: daha önce kutlanmış anahtarlar.
MotivationPick? pickMotivation({
  required String day,
  required MotivationContent content,
  List<MotivationSignal> signals = const [],
  Set<String> recentIds = const {},
  Set<String> achievedMilestones = const {},
  bool easyDay = false,
}) {
  final rng = Random(motivationSeed(day));

  // 1) Kutlama: sinyal sırasıyla ilk uygun olan.
  for (final s in signals) {
    final t = content.template(s.templateId);
    if (t == null || t.kind != TemplateKind.celebration) continue;
    if (!meetsTemplateMin(t, s.params)) continue;
    final base = s.milestoneKey ?? t.id;
    final at = t.at;
    if (at == null) {
      if (achievedMilestones.contains(base)) continue;
      return MotivationPick(
        type: MotivationCardType.celebration,
        contentId: t.id,
        params: s.params,
        milestones: [base],
      );
    }
    final n = s.params['n']?.number;
    if (n == null) continue;
    final reached = [for (final a in at) if (a <= n) a];
    if (reached.isEmpty) continue;
    final top = reached.last;
    if (achievedMilestones.contains('$base:$top')) continue;
    return MotivationPick(
      type: MotivationCardType.celebration,
      contentId: t.id,
      params: {...s.params, 'n': CountParam(top)},
      // Atlanan küçük taşlar da kutlanmış sayılır (tekrar çıkmasın).
      milestones: [
        for (final a in reached)
          if (!achievedMilestones.contains('$base:$a')) '$base:$a',
      ],
    );
  }

  bool fresh(String id) => !recentIds.contains(id);
  List<T> preferFresh<T>(Iterable<T> all, String Function(T) id) {
    final list = all.toList();
    final f = [for (final x in list) if (fresh(id(x))) x];
    return f.isEmpty ? list : f;
  }

  final quotes = preferFresh(
      content.quotes.where((q) => !easyDay || q.isGentle), (q) => q.id);
  final challenges = preferFresh(
      content.challenges.where((c) => !easyDay || c.hardDayOk), (c) => c.id);
  final facts = preferFresh(content.facts, (f) => f.id);

  // Veri kartlarında yedek yok: hepsi yakın zamanda gösterildiyse atlanır.
  List<MotivationSignal> dataOf(TemplateKind kind) {
    final seen = <String>{};
    return [
      for (final s in signals)
        if (content.template(s.templateId) case final t?
            when t.kind == kind &&
                fresh(t.id) &&
                meetsTemplateMin(t, s.params) &&
                seen.add(t.id))
          s,
    ];
  }

  final data = dataOf(TemplateKind.data);
  final lookback = dataOf(TemplateKind.lookback);

  final sizes = {
    MotivationCardType.quote: quotes.length,
    MotivationCardType.challenge: challenges.length,
    MotivationCardType.fact: facts.length,
    MotivationCardType.data: data.length,
    MotivationCardType.lookback: lookback.length,
  };
  final options = <(MotivationCardType, int)>[
    for (final e in _weights.entries)
      if (sizes[e.key]! > 0) (e.key, easyDay ? e.value.$2 : e.value.$1),
  ];
  if (options.isEmpty) return null;

  final total = options.fold(0, (s, o) => s + o.$2);
  var roll = rng.nextInt(total);
  var type = options.last.$1;
  for (final (t, w) in options) {
    if (roll < w) {
      type = t;
      break;
    }
    roll -= w;
  }

  final index = rng.nextInt(sizes[type]!);
  return switch (type) {
    MotivationCardType.quote =>
      MotivationPick(type: type, contentId: quotes[index].id),
    MotivationCardType.challenge =>
      MotivationPick(type: type, contentId: challenges[index].id),
    MotivationCardType.fact =>
      MotivationPick(type: type, contentId: facts[index].id),
    MotivationCardType.data => MotivationPick(
        type: type,
        contentId: data[index].templateId,
        params: data[index].params),
    MotivationCardType.lookback => MotivationPick(
        type: type,
        contentId: lookback[index].templateId,
        params: lookback[index].params),
    MotivationCardType.celebration => null, // yukarıda ele alındı
  };
}
