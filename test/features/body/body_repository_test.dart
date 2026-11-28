import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/db/app_database.dart';
import 'package:faderon/core/db/enums.dart';
import 'package:faderon/features/body/data/body_models.dart';
import 'package:faderon/features/body/data/body_repository.dart';

void main() {
  late AppDatabase db;
  late BodyRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BodyRepository(db.bodyDao, clock: () => DateTime(2026, 11, 23, 9));
  });
  tearDown(() => db.close());

  BodyMetricSummary summaryOf(List<BodyMetricSummary> list, BodyMetric m) =>
      list.singleWhere((s) => s.metric == m);

  test('her ölçü için son iki kayıt ve fark', () async {
    await repo.addMeasurement(BodyMetric.weight, 83.0,
        at: DateTime(2026, 11, 20, 8));
    await repo.addMeasurement(BodyMetric.weight, 82.4);
    await repo.addMeasurement(BodyMetric.waist, 86);

    final list = await repo.watchSummaries().first;
    expect(list.map((s) => s.metric), BodyMetric.values);

    final weight = summaryOf(list, BodyMetric.weight);
    expect(weight.latest!.value, 82.4);
    expect(weight.latest!.day, '2026-11-23');
    expect(weight.previous!.value, 83.0);
    expect(weight.change, closeTo(-0.6, 1e-9));

    final waist = summaryOf(list, BodyMetric.waist);
    expect(waist.latest!.value, 86);
    expect(waist.previous, isNull);
    expect(waist.change, isNull);

    expect(summaryOf(list, BodyMetric.neck).latest, isNull);
  });

  test('geçmiş: son 10 kayıt, eskiden yeniye', () async {
    for (var i = 1; i <= 12; i++) {
      await repo.addMeasurement(BodyMetric.weight, 80.0 + i,
          at: DateTime(2026, 11, i, 8));
    }
    await repo.addMeasurement(BodyMetric.waist, 90);

    final history = await repo.watchHistory(BodyMetric.weight).first;
    expect(history, hasLength(10));
    expect(history.first.value, 83.0);
    expect(history.last.value, 92.0);
    expect(history.every((e) => e.metric == BodyMetric.weight), isTrue);
  });

  test('silinen kayıt görünmez', () async {
    await repo.addMeasurement(BodyMetric.weight, 83.0,
        at: DateTime(2026, 11, 20, 8));
    final id = await repo.addMeasurement(BodyMetric.weight, 82.4);
    await repo.deleteMeasurement(id);

    final weight =
        summaryOf(await repo.watchSummaries().first, BodyMetric.weight);
    expect(weight.latest!.value, 83.0);
    expect(weight.previous, isNull);
  });

  test('geçersiz değerler', () {
    expect(() => repo.addMeasurement(BodyMetric.weight, 0),
        throwsArgumentError);
    expect(() => repo.addMeasurement(BodyMetric.waist, -5),
        throwsArgumentError);
    expect(() => repo.addMeasurement(BodyMetric.bodyFat, 100),
        throwsArgumentError);
  });

  test('birimler ve adımlar', () {
    expect(BodyMetric.weight.unit, BodyUnit.kg);
    expect(BodyMetric.bodyFat.unit, BodyUnit.percent);
    expect(BodyMetric.shoulder.unit, BodyUnit.cm);
    expect(BodyMetric.weight.metricStep, 0.1);
    expect(BodyMetric.thigh.metricStep, 0.5);
  });
}
