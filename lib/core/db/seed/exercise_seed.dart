import 'dart:convert';

import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';

/// `assets/seed/exercises.json` dosyasının Dart karşılığı.
/// Dosya `tool/gen_exercises.py` ile üretilir.
class ExerciseSeed {
  const ExerciseSeed({required this.version, required this.exercises});

  static const assetPath = 'assets/seed/exercises.json';
  static const seedName = 'exercises';

  final int version;
  final List<SeedExercise> exercises;

  factory ExerciseSeed.fromJsonString(String source) =>
      ExerciseSeed.fromJson(jsonDecode(source) as Map<String, dynamic>);

  factory ExerciseSeed.fromJson(Map<String, dynamic> json) => ExerciseSeed(
        version: json['version'] as int,
        exercises: [
          for (final e in json['exercises'] as List)
            SeedExercise.fromJson(e as Map<String, dynamic>),
        ],
      );
}

class SeedExercise {
  const SeedExercise({
    required this.id,
    required this.muscle,
    required this.equipment,
    required this.tracking,
    required this.names,
  });

  final String id;
  final MuscleGroup muscle;
  final Equipment equipment;
  final ExerciseTracking tracking;

  /// dil kodu → (ad, arama takma adları)
  final Map<String, ({String name, String? aliases})> names;

  /// Geçersiz enum adı varsa ArgumentError fırlatır (test bunu yakalar).
  factory SeedExercise.fromJson(Map<String, dynamic> json) => SeedExercise(
        id: json['id'] as String,
        muscle: MuscleGroup.values.byName(json['muscle'] as String),
        equipment: Equipment.values.byName(json['equipment'] as String),
        tracking: ExerciseTracking.values.byName(json['tracking'] as String),
        names: {
          for (final MapEntry(:key, :value)
              in (json['names'] as Map<String, dynamic>).entries)
            key: (
              name: (value as Map<String, dynamic>)['name'] as String,
              aliases: value['aliases'] as String?,
            ),
        },
      );
}

/// Hazır egzersizleri veritabanına yükler. Aynı sürüm zaten yüklüyse hiçbir şey
/// yapmaz. Yeni sürümde mevcut satırlar güncellenir (ID'ler sabit olduğu için
/// kullanıcının antrenman geçmişi bozulmaz). `true` → yükleme yapıldı.
Future<bool> seedExercises(AppDatabase db, ExerciseSeed seed) async {
  final current = await (db.select(db.seedVersions)
        ..where((t) => t.name.equals(ExerciseSeed.seedName)))
      .getSingleOrNull();
  if (current != null && current.version >= seed.version) return false;

  final now = nowMs();
  await db.batch((b) {
    for (final e in seed.exercises) {
      b.insert(
        db.exercises,
        ExercisesCompanion.insert(
          id: Value(e.id),
          primaryMuscle: e.muscle,
          equipment: e.equipment,
          tracking: Value(e.tracking),
        ),
        onConflict: DoUpdate((_) => ExercisesCompanion(
              primaryMuscle: Value(e.muscle),
              equipment: Value(e.equipment),
              tracking: Value(e.tracking),
              updatedAt: Value(now),
            )),
      );
      for (final MapEntry(key: locale, value: n) in e.names.entries) {
        b.insert(
          db.exerciseTranslations,
          ExerciseTranslationsCompanion.insert(
            exerciseId: e.id,
            locale: locale,
            name: n.name,
            searchAliases: Value(n.aliases),
          ),
          onConflict: DoUpdate((_) => ExerciseTranslationsCompanion(
                name: Value(n.name),
                searchAliases: Value(n.aliases),
              )),
        );
      }
    }
    b.insert(
      db.seedVersions,
      SeedVersionsCompanion.insert(
          name: ExerciseSeed.seedName, version: seed.version),
      mode: InsertMode.insertOrReplace,
    );
  });
  return true;
}
