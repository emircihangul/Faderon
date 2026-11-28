import 'package:flutter_test/flutter_test.dart';
import 'package:faderon/core/utils/dates.dart';
import 'package:faderon/core/utils/units.dart';

void main() {
  group('dates', () {
    test('dayKey sıfırla doldurur', () {
      expect(dayKey(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('parseDayKey ↔ dayKey', () {
      expect(dayKey(parseDayKey('2026-11-21')), '2026-11-21');
    });
  });

  group('units', () {
    test('kg ↔ lb', () {
      expect(kgToLb(100), closeTo(220.46, 0.01));
      expect(lbToKg(kgToLb(72.5)), closeTo(72.5, 1e-9));
    });

    test('formatWeight dile göre biçimler', () {
      expect(formatWeight(72.5, UnitSystem.metric, 'tr'), '72,5 kg');
      expect(formatWeight(1000, UnitSystem.metric, 'en'), '1,000 kg');
      expect(formatWeight(100, UnitSystem.imperial, 'en'), '220.5 lb');
    });
  });
}
