import 'package:intl/intl.dart';

/// Veritabanında her şey metrik saklanır; dönüşüm sadece arayüzde yapılır.
enum UnitSystem { metric, imperial }

const double _kgPerLb = 0.45359237;
const double _cmPerInch = 2.54;
const double _gPerOz = 28.349523125;

double kgToLb(double kg) => kg / _kgPerLb;
double lbToKg(double lb) => lb * _kgPerLb;
double cmToInch(double cm) => cm / _cmPerInch;
double inchToCm(double inch) => inch * _cmPerInch;

/// Kullanıcının girdiği ağırlığı (seçili birimde) kg'a çevirir.
double weightToKg(double value, UnitSystem system) =>
    system == UnitSystem.metric ? value : lbToKg(value);

/// kg değerini seçili birime ve dile göre biçimler: "72,5 kg" / "159.8 lb".
String formatWeight(double kg, UnitSystem system, String locale) {
  final isMetric = system == UnitSystem.metric;
  final value = isMetric ? kg : kgToLb(kg);
  final formatted = NumberFormat('#,##0.#', locale).format(value);
  return '$formatted ${isMetric ? 'kg' : 'lb'}';
}

/// Kullanıcının girdiği uzunluğu (seçili birimde) cm'ye çevirir.
double lengthToCm(double value, UnitSystem system) =>
    system == UnitSystem.metric ? value : inchToCm(value);

/// cm değerini seçili birime ve dile göre biçimler: "86,5 cm" / "34.1 in".
String formatLength(double cm, UnitSystem system, String locale) {
  final isMetric = system == UnitSystem.metric;
  final value = isMetric ? cm : cmToInch(cm);
  final formatted = NumberFormat('#,##0.#', locale).format(value);
  return '$formatted ${isMetric ? 'cm' : 'in'}';
}

double gramsToOz(double g) => g / _gPerOz;
double ozToGrams(double oz) => oz * _gPerOz;
