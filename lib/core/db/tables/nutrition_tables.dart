import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Besinler: hazır liste (seed) + kullanıcının eklediği. Değerler 100 g
/// başına. Hazır besinin adı [FoodTranslations]'tan, kullanıcınınki
/// [customName]'den gelir.
@DataClassName('FoodRow')
class Foods extends Table with SyncColumns {
  TextColumn get customName => text().nullable()();
  TextColumn get brand => text().nullable()();
  TextColumn get kind =>
      textEnum<FoodKind>().withDefault(Constant(FoodKind.basic.name))();

  /// meat, dairy, dish ... (hazır listedeki grup; filtre ve sıralama için).
  TextColumn get foodGroup => text().nullable()();

  /// turkish, italian, generic ...
  TextColumn get cuisine => text().nullable()();
  RealColumn get kcalPer100g => real()();
  RealColumn get proteinPer100g => real()();
  RealColumn get carbsPer100g => real()();
  RealColumn get fatPer100g => real()();
  TextColumn get source =>
      textEnum<FoodSource>().withDefault(Constant(FoodSource.user.name))();

  /// USDA'da birebir karşılığı olmayıp en yakın besinle eşlenenler.
  BoolColumn get approx => boolean().withDefault(const Constant(false))();
  TextColumn get barcode => text().nullable()();

  /// Arşivlenen besin aramada görünmez ama geçmiş kayıtlarda kalır.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hazır besin adları, dil başına bir satır.
@DataClassName('FoodTranslationRow')
class FoodTranslations extends Table {
  TextColumn get foodId =>
      text().references(Foods, #id, onDelete: KeyAction.cascade)();
  TextColumn get locale => text()();
  TextColumn get name => text()();

  /// Aramada eşleşen diğer adlar, virgülle: "tavuk fileto, ızgara tavuk".
  TextColumn get searchAliases => text().nullable()();

  @override
  Set<Column> get primaryKey => {foodId, locale};
}

/// Besinin porsiyonları ("1 kase = 250 g"). Hazır porsiyonların id'si
/// `<foodId>:<unitKey>` (yeni sürümde yeniden yazılır).
@DataClassName('FoodPortionRow')
class FoodPortions extends Table {
  TextColumn get id => text()();
  TextColumn get foodId =>
      text().references(Foods, #id, onDelete: KeyAction.cascade)();
  TextColumn get unitKey => text()();

  /// Kullanıcının verdiği ad (unitKey = custom).
  TextColumn get customName => text().nullable()();
  RealColumn get grams => real()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Porsiyon birimleri (kepçe, su bardağı, cup ...). Hazır listeyle gelir.
@DataClassName('PortionUnitRow')
class PortionUnits extends Table {
  TextColumn get unitKey => text()();

  /// Hacim birimiyse ml.
  RealColumn get ml => real().nullable()();

  /// Öne çıktığı bölgeler, virgülle ("tr", "us"); boş → her yerde.
  TextColumn get regions => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {unitKey};
}

@DataClassName('PortionUnitTranslationRow')
class PortionUnitTranslations extends Table {
  TextColumn get unitKey =>
      text().references(PortionUnits, #unitKey, onDelete: KeyAction.cascade)();
  TextColumn get locale => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {unitKey, locale};
}

/// Öğün kaydı. Besin değerleri kayıt anındaki hâliyle saklanır (snapshot):
/// besin sonradan değişse de geçmiş günler bozulmaz.
@DataClassName('MealEntryRow')
class MealEntries extends Table with SyncColumns {
  /// 'YYYY-MM-DD'
  TextColumn get day => text()();
  TextColumn get mealType => textEnum<MealType>()();
  TextColumn get foodId => text().references(Foods, #id)();

  /// Porsiyonla girildiyse (FK yok: hazır porsiyonlar sürümle yeniden yazılır).
  TextColumn get portionId => text().nullable()();
  TextColumn get unitKey => text().nullable()();
  RealColumn get portionCount => real().nullable()();

  /// Her zaman dolu: porsiyonla girilse de grama çevrilir.
  RealColumn get amountG => real()();
  IntColumn get loggedAt => integer()();
  RealColumn get kcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatG => real()();

  @override
  Set<Column> get primaryKey => {id};
}
