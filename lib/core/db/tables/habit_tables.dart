import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Su kayıtları: her içiş ayrı satır (geri alınabilsin diye).
@DataClassName('WaterLogRow')
class WaterLogs extends Table with SyncColumns {
  /// 'YYYY-MM-DD'
  TextColumn get day => text()();

  /// UTC epoch ms
  IntColumn get loggedAt => integer()();
  IntColumn get amountMl => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Kullanıcının tanımladığı alışkanlıklar. Adları çevrilmez.
@DataClassName('HabitRow')
class Habits extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get kind => textEnum<HabitKind>()();

  /// Sadece count türünde: günlük hedef (ör. 20).
  RealColumn get targetValue => real().nullable()();

  /// Sadece count türünde: birim adı, kullanıcının yazdığı gibi ("sayfa").
  TextColumn get unit => text().nullable()();

  /// count türünde − / + tuşlarının adımı.
  RealColumn get step => real().withDefault(const Constant(1))();
  TextColumn get icon => text().nullable()();

  /// ARGB renk (null → kanal rengi).
  IntColumn get color => integer().nullable()();
  IntColumn get orderIndex => integer()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Alışkanlığın günlük değeri. Gün başına tek satır; geri almak değeri 0
/// yapar (satır silinmez, böylece unique anahtar sorun çıkarmaz).
@DataClassName('HabitLogRow')
class HabitLogs extends Table with SyncColumns {
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  /// 'YYYY-MM-DD'
  TextColumn get day => text()();

  /// boolean: 1 / 0. count: o günkü toplam.
  RealColumn get value => real()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {habitId, day},
      ];
}

/// Uyku kayıtları. [day] = uyanılan gün; gün başına bir kayıt tutulur.
@DataClassName('SleepLogRow')
class SleepLogs extends Table with SyncColumns {
  TextColumn get day => text()();

  /// UTC epoch ms
  IntColumn get bedTime => integer()();

  /// UTC epoch ms
  IntColumn get wakeTime => integer()();

  /// 1–5, isteğe bağlı.
  IntColumn get quality => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
