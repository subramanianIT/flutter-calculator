import '../models/unit_conversion.dart';

/// Converts a value between any two units in the same category.
double convertUnit({
  required double value,
  required UnitDefinition from,
  required UnitDefinition to,
}) {
  if (from.id == to.id) return value;
  final base = from.toBase(value);
  return to.fromBase(base);
}

/// Formats converted values cleanly without floating-point noise.
String formatConvertedValue(double value) {
  if (value.isNaN || value.isInfinite) return 'Error';
  final normalized = value.abs() < 1e-12 ? 0.0 : value;
  final absVal = normalized.abs();

  if (absVal != 0 && (absVal >= 1e12 || absVal < 1e-6)) {
    var exp = normalized.toStringAsExponential(6);
    exp = exp.replaceAll(RegExp(r'\.?0+e'), 'e');
    return exp;
  }

  var text = normalized.toStringAsPrecision(10);
  if (text.contains('e')) {
    return text.replaceAll(RegExp(r'\.?0+e'), 'e');
  }
  if (text.contains('.')) {
    text = text.replaceAll(RegExp(r'0+$'), '');
    text = text.replaceAll(RegExp(r'\.$'), '');
  }
  return text == '-0' ? '0' : text;
}
