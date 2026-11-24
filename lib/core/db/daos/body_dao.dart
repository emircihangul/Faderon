import 'package:drift/drift.dart';

import '../../utils/dates.dart';
import '../app_database.dart';
import '../enums.dart';
import '../tables/common.dart';

part 'body_dao.g.dart';

@DriftAccessor(tables: [BodyMeasurements])
class BodyDao extends DatabaseAccessor<AppDatabase> with _$BodyDaoMixin {
  BodyDao(super.db);

  /// Silinmemiş tüm ölçümler, yeniden eskiye.
  Stream<List<BodyMeasurementRow>> watchAll() => (select(bodyMeasurements)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([
          (t) => OrderingTerm.desc(t.measuredAt),
          (t) => OrderingTerm.desc(t.createdAt),
        ]))
      .watch();

  /// Bir ölçü türünün son [limit] kaydı, yeniden eskiye.
  Stream<List<BodyMeasurementRow>> watchMetric(BodyMetric type,
          {int limit = 10}) =>
      (select(bodyMeasurements)
            ..where((t) => t.deletedAt.isNull() & t.type.equalsValue(type))
            ..orderBy([
              (t) => OrderingTerm.desc(t.measuredAt),
              (t) => OrderingTerm.desc(t.createdAt),
            ])
            ..limit(limit))
          .watch();

  Future<String> insertMeasurement({
    required BodyMetric type,
    required double value,
    required int measuredAt,
  }) async {
    final id = newId();
    await into(bodyMeasurements).insert(BodyMeasurementsCompanion.insert(
      id: Value(id),
      measuredAt: measuredAt,
      day: dayOfMs(measuredAt),
      type: type,
      value: value,
    ));
    return id;
  }

  Future<void> softDelete(String id) {
    final now = nowMs();
    return (update(bodyMeasurements)..where((t) => t.id.equals(id))).write(
      BodyMeasurementsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
