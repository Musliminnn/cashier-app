import 'package:intl/intl.dart';

/// Utility class for formatting currency values
class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Format double value to Indonesian Rupiah currency string
  /// Example: 50000 -> "Rp 50.000"
  static String format(double value) {
    return _formatter.format(value);
  }

  /// Format integer value to Indonesian Rupiah currency string
  static String formatInt(int value) {
    return _formatter.format(value);
  }
}
