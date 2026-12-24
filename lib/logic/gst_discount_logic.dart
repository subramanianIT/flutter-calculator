/// Calculation modes for the built-in GST & Discount quick tool.
enum GstToolMode {
  addGst('Add GST'),
  removeGst('Remove GST'),
  discount('Discount');

  const GstToolMode(this.label);

  final String label;
}

/// Output summary produced by [calculateGstOrDiscount].
class GstResult {
  const GstResult({
    required this.netAmount,
    required this.adjustmentAmount,
    required this.totalAmount,
    required this.ratePercent,
    required this.mode,
  });

  final double netAmount;

  /// Tax value (for GST modes) or discount savings (for discount mode).
  final double adjustmentAmount;
  final double totalAmount;
  final double ratePercent;
  final GstToolMode mode;
}

/// Computes Net Amount, Tax/Discount Value, and Total for GST & Discount modes.
GstResult calculateGstOrDiscount({
  required double amount,
  required double ratePercent,
  required GstToolMode mode,
}) {
  final safeAmount = amount.isFinite && amount > 0 ? amount : 0.0;
  final safeRate = ratePercent.isFinite && ratePercent >= 0 ? ratePercent : 0.0;

  switch (mode) {
    case GstToolMode.addGst:
      final tax = safeAmount * (safeRate / 100.0);
      return GstResult(
        netAmount: safeAmount,
        adjustmentAmount: tax,
        totalAmount: safeAmount + tax,
        ratePercent: safeRate,
        mode: mode,
      );
    case GstToolMode.removeGst:
      final divisor = 1.0 + (safeRate / 100.0);
      final net = safeAmount / divisor;
      final tax = safeAmount - net;
      return GstResult(
        netAmount: net,
        adjustmentAmount: tax,
        totalAmount: safeAmount,
        ratePercent: safeRate,
        mode: mode,
      );
    case GstToolMode.discount:
      final clampedRate = safeRate > 100 ? 100.0 : safeRate;
      final savings = safeAmount * (clampedRate / 100.0);
      return GstResult(
        netAmount: safeAmount,
        adjustmentAmount: savings,
        totalAmount: safeAmount - savings,
        ratePercent: clampedRate,
        mode: mode,
      );
  }
}

/// Formats currency-style amounts neatly to 2 decimal places (stripping `.00` optional).
String formatToolAmount(double value) {
  if (!value.isFinite) return '0.00';
  final rounded = value.abs() < 1e-9 ? 0.0 : value;
  final fixed = rounded.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final isNeg = intPart.startsWith('-');
  final digits = isNeg ? intPart.substring(1) : intPart;

  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buffer.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write(',');
    }
  }
  return '${isNeg ? '-' : ''}$buffer.${parts[1]}';
}
