import 'package:drift/drift.dart';

import '../enums.dart';
import 'common.dart';

/// Vücut ölçüleri: her satır tek bir ölçü (kilo, bel, yağ % ...).
/// Değer hep metrik: kg / cm / %.
@DataClassName('BodyMeasurementRow')
class BodyMeasurements extends Table with SyncColumns {
  /// Ölçümün yapıldığı an (UTC epoch ms).
  IntColumn get measuredAt => integer()();

  /// 'YYYY-MM-DD' (ölçümün yerel günü).
  TextColumn get day => text()();
  TextColumn get type => textEnum<BodyMetric>()();
  RealColumn get value => real()();

  @override
  Set<Column> get primaryKey => {id};
}
