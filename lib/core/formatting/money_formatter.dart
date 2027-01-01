abstract final class MoneyFormatter {
  static String? formatMinor(int? minor, {String? currency}) {
    if (minor == null || minor <= 0) {
      return null;
    }

    return formatMinorOrZero(minor, currency: currency);
  }

  static String formatMinorOrZero(int minor, {String? currency}) {
    final String normalized = (currency ?? 'IDR').trim().toUpperCase();
    final bool negative = minor < 0;
    final int absMinor = minor.abs();
    final int major = absMinor ~/ 100;
    final int fraction = absMinor % 100;
    final String grouped = _groupThousands(major);
    final String sign = negative ? '-' : '';

    if (normalized == 'IDR') {
      return fraction == 0
          ? '${sign}Rp $grouped'
          : '${sign}Rp $grouped.${fraction.toString().padLeft(2, '0')}';
    }

    return '$sign$normalized $grouped.${fraction.toString().padLeft(2, '0')}';
  }

  static String _groupThousands(int value) {
    final bool negative = value < 0;
    final String digits = value.abs().toString();
    final StringBuffer buffer = new StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }

    return negative ? '-$buffer' : buffer.toString();
  }
}
