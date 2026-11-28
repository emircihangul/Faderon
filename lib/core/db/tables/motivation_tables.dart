import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Her gün gösterilen motivasyon kartı. Gün başına tek satır: kart ilk
/// seçildiğinde yazılır, gün içinde değişmez (zor gün açılırsa yumuşak bir
/// kartla değiştirilebilir). İçeriğin kendisi `assets/motivation/<dil>/`
/// altında; burada sadece dilden bağımsız id tutulur.
@DataClassName('DailyMotivationRow')
class DailyMotivation extends Table {
  /// 'YYYY-MM-DD'
  TextColumn get day => text()();
  TextColumn get cardType => textEnum<MotivationCardType>()();

  /// Söz / meydan okuma / bilgi kartı id'si (q001, c001, f001) ya da
  /// şablon id'si (t_water_streak).
  TextColumn get contentId => text()();

  /// Şablon kartlarında yer tutucu değerleri (JSON, ham değerler; dile göre
  /// biçimleme ekranda yapılır). Diğer kartlarda null.
  TextColumn get params => text().nullable()();

  /// Meydan okuma tamamlandıysa UTC epoch ms.
  IntColumn get challengeCompletedAt => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {day};
}

/// Gösterilmiş kutlamalar: her kilometre taşı bir kez kutlansın diye.
/// Anahtar örnekleri: `t_cel_first_workout`, `t_cel_workouts:25`,
/// `t_cel_streak:<alışkanlık id>:<serinin başladığı gün>:7`.
@DataClassName('MilestoneRow')
class Milestones extends Table with SyncColumns {
  TextColumn get milestoneKey => text().unique()();

  /// UTC epoch ms
  IntColumn get achievedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
