import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// assets/motivation/<dil>/*.json dosyalarını kontrol eder (tool/gen_motivation.py üretir).
// Seçici servis (motivation_picker) Bugün sekmesi sohbetinde yazılınca ona ait testler ayrıca eklenecek.

const _langs = ['tr', 'en'];
const _files = ['quotes', 'challenges', 'facts', 'templates'];

Map<String, dynamic> _read(String lang, String name) =>
    jsonDecode(File('assets/motivation/$lang/$name.json').readAsStringSync())
        as Map<String, dynamic>;

List<Map<String, dynamic>> _items(String lang, String name) =>
    (_read(lang, name)['items'] as List).cast<Map<String, dynamic>>();

Set<String> _placeholders(String s) =>
    RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

void main() {
  test('her dilde dört dosya var, sürüm ve dil alanları doğru', () {
    for (final lang in _langs) {
      for (final name in _files) {
        final json = _read(lang, name);
        expect(json['lang'], lang);
        expect(json['version'], isA<int>());
        expect(json['items'], isNotEmpty, reason: '$lang/$name');
      }
    }
  });

  test('hedef sayılara ulaşıldı', () {
    expect(_items('tr', 'quotes').length, greaterThanOrEqualTo(150));
    expect(_items('tr', 'challenges').length, greaterThanOrEqualTo(60));
    expect(_items('tr', 'facts').length, greaterThanOrEqualTo(60));
  });

  test('ID\'ler benzersiz ve iki dilde aynı sırada aynı', () {
    for (final name in _files) {
      final tr = _items('tr', name).map((e) => e['id']).toList();
      final en = _items('en', name).map((e) => e['id']).toList();
      expect(tr.toSet().length, tr.length, reason: name);
      expect(en, tr, reason: name);
    }
  });

  test('dilden bağımsız alanlar iki dilde aynı', () {
    const shared = {
      'quotes': ['tone', 'topic'],
      'challenges': ['area', 'effort', 'hard_day_ok'],
      'facts': ['topic', 'source', 'year'],
      'templates': ['kind'],
    };
    shared.forEach((name, keys) {
      final tr = _items('tr', name);
      final en = _items('en', name);
      for (var i = 0; i < tr.length; i++) {
        for (final k in keys) {
          expect(en[i][k], tr[i][k], reason: '$name ${tr[i]['id']} $k');
        }
      }
    });
  });

  test('zor gün modu için yeterli içerik var', () {
    final gentle =
        _items('tr', 'quotes').where((q) => q['tone'] == 'gentle').length;
    final easyChallenges =
        _items('tr', 'challenges').where((c) => c['hard_day_ok'] == true);
    expect(gentle, greaterThanOrEqualTo(30));
    expect(easyChallenges.length, greaterThanOrEqualTo(10));
  });

  test('her bilgi kartının kaynağı var', () {
    for (final lang in _langs) {
      for (final f in _items(lang, 'facts')) {
        expect(f['source'], isNotEmpty, reason: f['id'] as String);
      }
    }
  });

  test('şablonlarda TR ve EN yer tutucuları aynı', () {
    final tr = _items('tr', 'templates');
    final en = _items('en', 'templates');
    for (var i = 0; i < tr.length; i++) {
      expect(_placeholders(en[i]['text'] as String),
          _placeholders(tr[i]['text'] as String),
          reason: tr[i]['id'] as String);
    }
  });
}
