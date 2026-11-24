// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_dao.dart';

// ignore_for_file: type=lint
mixin _$NutritionDaoMixin on DatabaseAccessor<AppDatabase> {
  $FoodsTable get foods => attachedDatabase.foods;
  $FoodTranslationsTable get foodTranslations =>
      attachedDatabase.foodTranslations;
  $FoodPortionsTable get foodPortions => attachedDatabase.foodPortions;
  $PortionUnitsTable get portionUnits => attachedDatabase.portionUnits;
  $PortionUnitTranslationsTable get portionUnitTranslations =>
      attachedDatabase.portionUnitTranslations;
  $MealEntriesTable get mealEntries => attachedDatabase.mealEntries;
  NutritionDaoManager get managers => NutritionDaoManager(this);
}

class NutritionDaoManager {
  final _$NutritionDaoMixin _db;
  NutritionDaoManager(this._db);
  $$FoodsTableTableManager get foods =>
      $$FoodsTableTableManager(_db.attachedDatabase, _db.foods);
  $$FoodTranslationsTableTableManager get foodTranslations =>
      $$FoodTranslationsTableTableManager(
        _db.attachedDatabase,
        _db.foodTranslations,
      );
  $$FoodPortionsTableTableManager get foodPortions =>
      $$FoodPortionsTableTableManager(_db.attachedDatabase, _db.foodPortions);
  $$PortionUnitsTableTableManager get portionUnits =>
      $$PortionUnitsTableTableManager(_db.attachedDatabase, _db.portionUnits);
  $$PortionUnitTranslationsTableTableManager get portionUnitTranslations =>
      $$PortionUnitTranslationsTableTableManager(
        _db.attachedDatabase,
        _db.portionUnitTranslations,
      );
  $$MealEntriesTableTableManager get mealEntries =>
      $$MealEntriesTableTableManager(_db.attachedDatabase, _db.mealEntries);
}
