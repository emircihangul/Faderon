import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/db/seed/exercise_seed.dart';

/// assets/seed/exercises.json'un bozulmadığını kontrol eder.
void main() {
  final seed = ExerciseSeed.fromJsonString(
      File(ExerciseSeed.assetPath).readAsStringSync());

  test('ID\'ler benzersiz', () {
    final ids = seed.exercises.map((e) => e.id).toSet();
    expect(ids.length, seed.exercises.length);
  });

  test('her egzersizin TR ve EN adı var', () {
    for (final e in seed.exercises) {
      expect(e.names['en']?.name, isNotEmpty, reason: e.id);
      expect(e.names['tr']?.name, isNotEmpty, reason: e.id);
    }
  });

  test('her dilde adlar benzersiz', () {
    for (final locale in ['en', 'tr']) {
      final names = seed.exercises.map((e) => e.names[locale]!.name).toSet();
      expect(names.length, seed.exercises.length, reason: locale);
    }
  });
}
