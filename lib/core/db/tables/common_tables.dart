import 'package:drift/drift.dart';

import '../../utils/units.dart';
import '../enums.dart';
import 'common.dart';

/// Tek satırlık profil. İlk açılışta varsayılan değerlerle oluşturulur.
/// Satır sınıfı elle yazıldı (aşağıda): Riverpod üreticisi Drift'in ürettiği
/// tipi göremediği için. Sütun eklersen UserProfileRow'a da ekle — Drift
/// uyuşmazlığı build sırasında hata olarak gösterir.
@UseRowClass(UserProfileRow)
class UserProfile extends Table with SyncColumns {
  TextColumn get displayName => text().nullable()();
  IntColumn get birthYear => integer().nullable()();
  RealColumn get heightCm => real().nullable()();
  TextColumn get unitSystem =>
      textEnum<UnitSystem>().withDefault(Constant(UnitSystem.metric.name))();

  /// null → telefonun dili kullanılır. Aksi halde 'tr' / 'en'.
  TextColumn get locale => text().nullable()();

  /// v3: tema tercihi. Varsayılan: telefonun ayarı.
  TextColumn get themePreference => textEnum<ThemePreference>()
      .withDefault(Constant(ThemePreference.system.name))();
  RealColumn get easyDayScale => real().withDefault(const Constant(0.5))();
  IntColumn get easyDaysPerMonth => integer().withDefault(const Constant(4))();

  /// v7: ilk açılış (karşılama) ekranı ne zaman tamamlandı / atlandı.
  /// null → uygulama açılınca karşılama ekranı gösterilir.
  IntColumn get onboardingDoneAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class UserProfileRow {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String? displayName;
  final int? birthYear;
  final double? heightCm;
  final UnitSystem unitSystem;
  final String? locale;
  final ThemePreference themePreference;
  final double easyDayScale;
  final int easyDaysPerMonth;
  final int? onboardingDoneAt;

  const UserProfileRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.displayName,
    this.birthYear,
    this.heightCm,
    required this.unitSystem,
    this.locale,
    required this.themePreference,
    required this.easyDayScale,
    required this.easyDaysPerMonth,
    this.onboardingDoneAt,
  });

  bool get onboardingDone => onboardingDoneAt != null;
}

/// Hedefler. Hedef değişince eski satır güncellenmez, yeni satır eklenir;
/// böylece geçmiş günler o günkü hedefle değerlendirilir.
@DataClassName('GoalRow')
class Goals extends Table with SyncColumns {
  TextColumn get type => textEnum<GoalType>()();
  RealColumn get value => real()();
  TextColumn get dayType =>
      textEnum<DayType>().withDefault(Constant(DayType.all.name))();

  /// 'YYYY-MM-DD' — bu günden itibaren geçerli.
  TextColumn get effectiveFrom => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// "Zor gün" olarak işaretlenen günler.
@DataClassName('EasyDayRow')
class EasyDays extends Table {
  TextColumn get day => text()();
  TextColumn get reason => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {day};
}
