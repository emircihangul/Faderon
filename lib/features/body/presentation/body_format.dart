import 'package:intl/intl.dart';

import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../l10n/app_localizations.dart';
import '../data/body_models.dart';

// Vücut ekranı için birim dönüşümü ve biçimler. Veritabanında hep metrik
// (kg / cm / %); ekranda kullanıcının birimi (kg–lb, cm–in).

String bodyMetricLabel(AppLocalizations l10n, BodyMetric m) => switch (m) {
      BodyMetric.weight => l10n.bodyMetricWeight,
      BodyMetric.waist => l10n.bodyMetricWaist,
      BodyMetric.chest => l10n.bodyMetricChest,
      BodyMetric.arm => l10n.bodyMetricArm,
      BodyMetric.hip => l10n.bodyMetricHip,
      BodyMetric.bodyFat => l10n.bodyMetricBodyFat,
      BodyMetric.neck => l10n.bodyMetricNeck,
      BodyMetric.thigh => l10n.bodyMetricThigh,
      BodyMetric.shoulder => l10n.bodyMetricShoulder,
    };

String bodyUnitLabel(BodyMetric m, UnitSystem u) {
  final metric = u == UnitSystem.metric;
  return switch (m.unit) {
    BodyUnit.kg => metric ? 'kg' : 'lb',
    BodyUnit.cm => metric ? 'cm' : 'in',
    BodyUnit.percent => '%',
  };
}

/// Metrik değer → ekrandaki birim. Imperial'de düğmenin çentiğine oturtulur
/// (75,3 kg → 166,007 lb → 166,0), yoksa kartlar "166,01" gösterip düğmeyle
/// çelişir.
double bodyToDisplay(BodyMetric m, double metricValue, UnitSystem u) {
  if (u == UnitSystem.metric) return metricValue;
  final v = switch (m.unit) {
    BodyUnit.kg => kgToLb(metricValue),
    BodyUnit.cm => cmToInch(metricValue),
    BodyUnit.percent => metricValue,
  };
  final step = bodyStep(m, u);
  return double.parse(((v / step).round() * step).toStringAsFixed(2));
}

/// Ekrandaki değer → metrik (saklanacak değer, 2 basamağa yuvarlanır).
double bodyToMetric(BodyMetric m, double displayValue, UnitSystem u) {
  final v = u == UnitSystem.metric
      ? displayValue
      : switch (m.unit) {
          BodyUnit.kg => lbToKg(displayValue),
          BodyUnit.cm => inchToCm(displayValue),
          BodyUnit.percent => displayValue,
        };
  return double.parse(v.toStringAsFixed(2));
}

/// Düğmenin bir çentiği (ekran biriminde): kg 0,1 · lb 0,2 · cm 0,5 ·
/// in 0,25 · % 0,1.
double bodyStep(BodyMetric m, UnitSystem u) {
  if (u == UnitSystem.metric) return m.metricStep;
  return switch (m.unit) {
    BodyUnit.kg => 0.2,
    BodyUnit.cm => 0.25,
    BodyUnit.percent => 0.1,
  };
}

/// Düğmenin sınırları (ekran biriminde, yuvarlak sayılar: çentikler
/// alt sınırdan sayıldığı için).
(double, double) bodyRange(BodyMetric m, UnitSystem u) {
  final metric = u == UnitSystem.metric;
  return switch (m.unit) {
    BodyUnit.kg => metric ? (20, 300) : (40, 660),
    BodyUnit.cm => metric ? (10, 250) : (4, 100),
    BodyUnit.percent => (2, 70),
  };
}

/// Hiç kaydı olmayan ölçüde düğmenin başlangıç değeri (metrik).
double bodyDefaultMetric(BodyMetric m) => switch (m) {
      BodyMetric.weight => 75,
      BodyMetric.waist => 85,
      BodyMetric.chest => 100,
      BodyMetric.arm => 35,
      BodyMetric.hip => 100,
      BodyMetric.bodyFat => 20,
      BodyMetric.neck => 38,
      BodyMetric.thigh => 55,
      BodyMetric.shoulder => 115,
    };

/// Değeri en yakın çentiğe oturtur ve sınırlar içinde tutar.
double bodySnap(double v, double step, (double, double) range) {
  final (lo, hi) = range;
  final snapped = lo + ((v - lo) / step).round() * step;
  return double.parse(snapped.clamp(lo, hi).toStringAsFixed(4));
}

/// "82,4" / "86,0" / "34,25"
String formatBodyValue(double v, String locale) =>
    NumberFormat('#,##0.0#', locale).format(v);

/// "+0,5" / "−0,6" / "±0" (yarım çentikten küçük fark ±0 sayılır).
String formatBodyChange(double d, double step, String locale) {
  if (d.abs() < step / 2) return '±0';
  return '${d > 0 ? '+' : '−'}${formatBodyValue(d.abs(), locale)}';
}
