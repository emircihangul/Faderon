import '../../../core/db/enums.dart';

/// Ölçünün saklandığı birim (hep metrik).
enum BodyUnit { kg, cm, percent }

extension BodyMetricInfo on BodyMetric {
  BodyUnit get unit => switch (this) {
        BodyMetric.weight => BodyUnit.kg,
        BodyMetric.bodyFat => BodyUnit.percent,
        _ => BodyUnit.cm,
      };

  /// Metrik girişte düğmenin bir çentiği: kilo ve yağ % 0,1, cm ölçüler 0,5.
  double get metricStep => unit == BodyUnit.cm ? 0.5 : 0.1;
}

/// Tek ölçüm kaydı.
class BodyEntry {
  const BodyEntry({
    required this.id,
    required this.metric,
    required this.value,
    required this.measuredAt,
    required this.day,
  });

  final String id;
  final BodyMetric metric;

  /// Metrik değer: kg / cm / %.
  final double value;

  /// UTC epoch ms
  final int measuredAt;

  /// 'YYYY-MM-DD'
  final String day;
}

/// Bir ölçü türünün son iki kaydı (ölçü seçme tuşları için).
class BodyMetricSummary {
  const BodyMetricSummary({required this.metric, this.latest, this.previous});

  final BodyMetric metric;
  final BodyEntry? latest;
  final BodyEntry? previous;

  /// Son kayıt − bir önceki (ikisi de yoksa null).
  double? get change => latest != null && previous != null
      ? latest!.value - previous!.value
      : null;
}
