import 'package:intl/intl.dart';

class GermanFormatters {
  static final NumberFormat _currencyWhole = NumberFormat.currency(
    locale: 'de_DE',
    symbol: '€',
    decimalDigits: 0,
  );

  static final NumberFormat _currencyExact = NumberFormat.currency(
    locale: 'de_DE',
    symbol: '€',
    decimalDigits: 2,
  );

  static final NumberFormat _percentTwo = NumberFormat('#,##0.00', 'de_DE');
  static final NumberFormat _percentOne = NumberFormat('#,##0.0', 'de_DE');

  /// Formats e.g. 280000 -> "280.000 €"
  static String euroWhole(double value) => _currencyWhole.format(value);

  /// Formats e.g. 1295.45 -> "1.295,45 €"
  static String euroExact(double value) => _currencyExact.format(value);

  /// Formats e.g. 4.05 -> "4,05 %"
  static String percent2(double value) => '${_percentTwo.format(value)} %';

  /// Formats e.g. 1.5 -> "1,5 %"
  static String percent1(double value) => '${_percentOne.format(value)} %';

  /// Formats signed spread e.g. +0,16 % or -0,18 % or ±0,00 %
  static String signedPercent2(double value) {
    if (value.abs() < 0.005) return '±0,00 %';
    final sign = value > 0 ? '+' : '';
    return '$sign${_percentTwo.format(value)} %';
  }

  /// Parses German or international numeric input (e.g. "350.000", "350000", "4,15", "4.15").
  static double parseNumber(String raw) {
    final trimmed = raw.trim().replaceAll('€', '').replaceAll('%', '').replaceAll(' ', '');
    if (trimmed.isEmpty) return 0.0;

    // If both dot and comma exist, treat dot as thousands separator and comma as decimal
    if (trimmed.contains('.') && trimmed.contains(',')) {
      final normalized = trimmed.replaceAll('.', '').replaceAll(',', '.');
      return double.tryParse(normalized) ?? 0.0;
    }

    // If only comma exists, treat comma as decimal separator
    if (trimmed.contains(',')) {
      final normalized = trimmed.replaceAll(',', '.');
      return double.tryParse(normalized) ?? 0.0;
    }

    // If only dot exists, distinguish thousands separator (e.g. "350.000") vs decimal ("4.15")
    if (trimmed.contains('.')) {
      final parts = trimmed.split('.');
      if (parts.length > 2) {
        // Multiple dots -> thousands separators (e.g. 1.250.000)
        return double.tryParse(trimmed.replaceAll('.', '')) ?? 0.0;
      }
      if (parts.length == 2 && parts[1].length == 3 && parts[0].isNotEmpty) {
        // Likely German thousands separator (e.g. "350.000" or "4.500")
        return double.tryParse(trimmed.replaceAll('.', '')) ?? 0.0;
      }
    }

    return double.tryParse(trimmed) ?? 0.0;
  }

  /// Formats a plain integer input string cleanly for display in TextEditingController.
  static String plainWhole(double value) {
    final nf = NumberFormat('#,##0', 'de_DE');
    return nf.format(value.round());
  }

  /// Formats a decimal rate cleanly for input field (e.g. "4,05").
  static String plainDecimal2(double value) {
    return _percentTwo.format(value);
  }
}
