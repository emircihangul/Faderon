import 'dart:convert';

import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';

/// `assets/seed/foods.json` dosyasının Dart karşılığı.
/// Dosya `tool/gen_foods.py` ile üretilir (bkz. claude/besin-listesi.md).
class FoodSeed {
  const FoodSeed({
    required this.version,
    required this.units,
    required this.foods,
  });

  static const assetPath = 'assets/seed/foods.json';
  static const seedName = 'foods';

  final int version;
  final List<SeedUnit> units;
  final List<SeedFood> foods;

  factory FoodSeed.fromJsonString(String source) =>
      FoodSeed.fromJson(jsonDecode(source) as Map<String, dynamic>);

  factory FoodSeed.fromJson(Map<String, dynamic> json) => FoodSeed(
        version: json['version'] as int,
        units: [
          for (final MapEntry(:key, :value)
              in (json['units'] as Map<String, dynamic>).entries)
            SeedUnit.fromJson(key, value as Map<String, dynamic>),
        ],
        foods: [
          for (final f in json['foods'] as List)
            SeedFood.fromJson(f as Map<String, dynamic>),
        ],
      );
}

class SeedUnit {
  const SeedUnit({
    required this.key,
    required this.names,
    this.ml,
    this.regions = const [],
  });

  final String key;

  /// dil kodu → ad
  final Map<String, String> names;
  final double? ml;
  final List<String> regions;

  factory SeedUnit.fromJson(String key, Map<String, dynamic> json) => SeedUnit(
        key: key,
        names: {
          for (final locale in const ['en', 'tr'])
            if (json[locale] != null) locale: json[locale] as String,
        },
        ml: (json['ml'] as num?)?.toDouble(),
        regions: [for (final r in json['regions'] as List? ?? []) r as String],
      );
}

class SeedPortion {
  const SeedPortion({
    required this.unit,
    required this.grams,
    required this.isDefault,
  });

  final String unit;
  final double grams;
  final bool isDefault;
}

class SeedFood {
  const SeedFood({
    required this.id,
    required this.kind,
    this.group,
    this.cuisine,
    this.approx = false,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.names,
    required this.portions,
  });

  final String id;
  final FoodKind kind;
  final String? group;
  final String? cuisine;
  final bool approx;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  /// dil kodu → (ad, arama takma adları)
  final Map<String, ({String name, String? aliases})> names;
  final List<SeedPortion> portions;

  /// Geçersiz enum adı varsa ArgumentError fırlatır (test bunu yakalar).
  factory SeedFood.fromJson(Map<String, dynamic> json) {
    final v = json['per100g'] as Map<String, dynamic>;
    double n(String k) => (v[k] as num).toDouble();
    return SeedFood(
      id: json['id'] as String,
      kind: FoodKind.values.byName(json['kind'] as String),
      group: json['group'] as String?,
      cuisine: json['cuisine'] as String?,
      approx: json['approx'] as bool? ?? false,
      kcal: n('kcal'),
      protein: n('protein'),
      carbs: n('carbs'),
      fat: n('fat'),
      names: {
        for (final MapEntry(:key, :value)
            in (json['names'] as Map<String, dynamic>).entries)
          key: (
            name: (value as Map<String, dynamic>)['name'] as String,
            aliases: value['aliases'] as String?,
          ),
      },
      portions: [
        for (final p in json['portions'] as List)
          SeedPortion(
            unit: (p as Map<String, dynamic>)['unit'] as String,
            grams: (p['grams'] as num).toDouble(),
            isDefault: p['default'] as bool? ?? false,
          ),
      ],
    );
  }
}

/// Hazır porsiyonun sabit id'si.
String seedPortionId(String foodId, String unit) => '$foodId:$unit';

/// Hazır besinleri veritabanına yükler. Aynı sürüm zaten yüklüyse hiçbir şey
/// yapmaz. Yeni sürümde besinler ve çeviriler güncellenir, hazır porsiyonlar
/// yeniden yazılır (öğün kayıtları gram + değer snapshot'ı tuttuğu için
/// geçmiş bozulmaz). `true` → yükleme yapıldı.
Future<bool> seedFoods(AppDatabase db, FoodSeed seed) async {
  final current = await (db.select(db.seedVersions)
        ..where((t) => t.name.equals(FoodSeed.seedName)))
      .getSingleOrNull();
  if (current != null && current.version >= seed.version) return false;

  final now = nowMs();
  final ids = [for (final f in seed.foods) f.id];
  await db.transaction(() async {
    await db.batch((b) {
      for (final u in seed.units) {
        b.insert(
          db.portionUnits,
          PortionUnitsCompanion.insert(
            unitKey: u.key,
            ml: Value(u.ml),
            regions: Value(u.regions.join(',')),
          ),
          mode: InsertMode.insertOrReplace,
        );
        for (final MapEntry(key: locale, value: name) in u.names.entries) {
          b.insert(
            db.portionUnitTranslations,
            PortionUnitTranslationsCompanion.insert(
                unitKey: u.key, locale: locale, name: name),
            mode: InsertMode.insertOrReplace,
          );
        }
      }
      for (final f in seed.foods) {
        b.insert(
          db.foods,
          FoodsCompanion.insert(
            id: Value(f.id),
            kind: Value(f.kind),
            foodGroup: Value(f.group),
            cuisine: Value(f.cuisine),
            kcalPer100g: f.kcal,
            proteinPer100g: f.protein,
            carbsPer100g: f.carbs,
            fatPer100g: f.fat,
            source: const Value(FoodSource.seed),
            approx: Value(f.approx),
          ),
          onConflict: DoUpdate((_) => FoodsCompanion(
                kind: Value(f.kind),
                foodGroup: Value(f.group),
                cuisine: Value(f.cuisine),
                kcalPer100g: Value(f.kcal),
                proteinPer100g: Value(f.protein),
                carbsPer100g: Value(f.carbs),
                fatPer100g: Value(f.fat),
                approx: Value(f.approx),
                updatedAt: Value(now),
              )),
        );
        for (final MapEntry(key: locale, value: n) in f.names.entries) {
          b.insert(
            db.foodTranslations,
            FoodTranslationsCompanion.insert(
              foodId: f.id,
              locale: locale,
              name: n.name,
              searchAliases: Value(n.aliases),
            ),
            onConflict: DoUpdate((_) => FoodTranslationsCompanion(
                  name: Value(n.name),
                  searchAliases: Value(n.aliases),
                )),
          );
        }
      }
    });
    // Hazır porsiyonları yeniden yaz.
    for (var i = 0; i < ids.length; i += 500) {
      final chunk = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
      await (db.delete(db.foodPortions)..where((t) => t.foodId.isIn(chunk)))
          .go();
    }
    await db.batch((b) {
      for (final f in seed.foods) {
        for (var i = 0; i < f.portions.length; i++) {
          final p = f.portions[i];
          b.insert(
            db.foodPortions,
            FoodPortionsCompanion.insert(
              id: seedPortionId(f.id, p.unit),
              foodId: f.id,
              unitKey: p.unit,
              grams: p.grams,
              isDefault: Value(p.isDefault),
              orderIndex: Value(i),
            ),
          );
        }
      }
      b.insert(
        db.seedVersions,
        SeedVersionsCompanion.insert(
            name: FoodSeed.seedName, version: seed.version),
        mode: InsertMode.insertOrReplace,
      );
    });
  });
  return true;
}
