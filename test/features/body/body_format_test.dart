import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/db/enums.dart';
import 'package:gym_app/core/utils/units.dart';
import 'package:gym_app/features/body/presentation/body_format.dart';

void main() {
  const metric = UnitSystem.metric;
  const imperial = UnitSystem.imperial;

  test('birim etiketleri', () {
    expect(bodyUnitLabel(BodyMetric.weight, metric), 'kg');
    expect(bodyUnitLabel(BodyMetric.weight, imperial), 'lb');
    expect(bodyUnitLabel(BodyMetric.waist, imperial), 'in');
    expect(bodyUnitLabel(BodyMetric.bodyFat, imperial), '%');
  });

  test('dönüşüm gidiş-dönüş', () {
    expect(bodyToDisplay(BodyMetric.weight, 80, metric), 80);
    expect(bodyToDisplay(BodyMetric.waist, 2.54, imperial), closeTo(1, 1e-9));
    // Düğmenin çentiğine oturur: 75,3 kg = 166,007 lb → 166,0; 85 cm → 33,5 in.
    expect(bodyToDisplay(BodyMetric.weight, 75.3, imperial), 166.0);
    expect(bodyToDisplay(BodyMetric.waist, 85, imperial), 33.5);
    expect(bodyToMetric(BodyMetric.weight, 176.4, imperial),
        closeTo(80.01, 0.01));
    expect(bodyToMetric(BodyMetric.bodyFat, 18.2, imperial), 18.2);
  });

  test('adım ve çentiğe oturtma', () {
    expect(bodyStep(BodyMetric.weight, metric), 0.1);
    expect(bodyStep(BodyMetric.weight, imperial), 0.2);
    expect(bodyStep(BodyMetric.chest, imperial), 0.25);
    final range = bodyRange(BodyMetric.weight, metric);
    expect(bodySnap(82.44, 0.1, range), 82.4);
    expect(bodySnap(500, 0.1, range), 300);
    expect(bodySnap(5, 0.1, range), 20);
  });

  test('biçimler', () {
    expect(formatBodyValue(82.4, 'tr'), '82,4');
    expect(formatBodyValue(86, 'tr'), '86,0');
    expect(formatBodyValue(34.25, 'en'), '34.25');
    expect(formatBodyChange(-0.6, 0.1, 'tr'), '−0,6');
    expect(formatBodyChange(0.5, 0.5, 'tr'), '+0,5');
    expect(formatBodyChange(0.02, 0.1, 'tr'), '±0');
  });
}
