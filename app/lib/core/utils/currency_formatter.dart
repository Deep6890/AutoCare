/// Formats numeric monetary values cleanly for display.
abstract final class CurrencyFormatter {
  /// Formats [amount] in Indian Rupees (`₹`) with Indian grouping separators.
  static String formatInr(double amount) {
    final bool negative = amount < 0;
    final double absValue = amount.abs();
    final bool hasFraction = (absValue - absValue.truncateToDouble()).abs() >= 0.005;
    final String fixed =
        hasFraction ? absValue.toStringAsFixed(2) : absValue.round().toString();
    final List<String> parts = fixed.split('.');
    final String integerPart = _formatIndianInteger(parts[0]);
    final String formatted =
        parts.length > 1 ? '₹$integerPart.${parts[1]}' : '₹$integerPart';
    return negative ? '-$formatted' : formatted;
  }

  static String _formatIndianInteger(String digits) {
    if (digits.length <= 3) {
      return digits;
    }
    final String lastThree = digits.substring(digits.length - 3);
    final String remaining = digits.substring(0, digits.length - 3);
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      final int fromRight = remaining.length - i;
      buffer.write(remaining[i]);
      if (fromRight > 1 && fromRight.isOdd) {
        buffer.write(',');
      }
    }
    return '$buffer,$lastThree';
  }
}
