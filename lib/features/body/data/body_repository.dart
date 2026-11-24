import '../../../core/db/app_database.dart';
import '../../../core/db/daos/body_dao.dart';
import '../../../core/db/enums.dart';
import 'body_models.dart';

class BodyRepository {
  BodyRepository(this._dao, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final BodyDao _dao;
  final DateTime Function() _clock;

  /// Her ölçü türü için son iki kayıt, [BodyMetric.values] sırasıyla.
  Stream<List<BodyMetricSummary>> watchSummaries() =>
      _dao.watchAll().map((rows) {
        final byType = <BodyMetric, List<BodyEntry>>{};
        for (final r in rows) {
          byType.putIfAbsent(r.type, () => []).add(_entry(r));
        }
        return [
          for (final m in BodyMetric.values)
            BodyMetricSummary(
              metric: m,
              latest: _at(byType[m], 0),
              previous: _at(byType[m], 1),
            ),
        ];
      });

  /// Bir ölçü türünün son [limit] kaydı, eskiden yeniye (grafik sırası).
  Stream<List<BodyEntry>> watchHistory(BodyMetric metric, {int limit = 10}) =>
      _dao
          .watchMetric(metric, limit: limit)
          .map((rows) => rows.reversed.map(_entry).toList());

  /// Ölçüm ekler. [value] metrik olmalı (kg / cm / %).
  Future<String> addMeasurement(BodyMetric metric, double value,
      {DateTime? at}) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, 'value', 'pozitif olmalı');
    }
    if (metric == BodyMetric.bodyFat && value >= 100) {
      throw ArgumentError.value(value, 'value', 'yağ oranı 100\'den küçük olmalı');
    }
    final when = at ?? _clock();
    return _dao.insertMeasurement(
      type: metric,
      value: value,
      measuredAt: when.toUtc().millisecondsSinceEpoch,
    );
  }

  Future<void> deleteMeasurement(String id) => _dao.softDelete(id);

  static BodyEntry? _at(List<BodyEntry>? list, int i) =>
      list != null && list.length > i ? list[i] : null;

  static BodyEntry _entry(BodyMeasurementRow r) => BodyEntry(
        id: r.id,
        metric: r.type,
        value: r.value,
        measuredAt: r.measuredAt,
        day: r.day,
      );
}
