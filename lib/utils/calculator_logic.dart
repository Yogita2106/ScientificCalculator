class CalcUtils {
  static String formatResult(double value) {
    if (value.isNaN) return 'Error';
    if (value.isInfinite) return value > 0 ? '∞' : '-∞';

    // Integer check
    if (value == value.truncate() && value.abs() < 1e12) {
      return value.toInt().toString();
    }

    // Very large or very small → scientific
    if (value.abs() >= 1e10 || (value.abs() < 1e-6 && value != 0)) {
      return value.toStringAsExponential(4)
          .replaceAll(RegExp(r'\.?0+e'), 'e');
    }

    // Normal decimal
    String s = value.toStringAsFixed(8);
    // Remove trailing zeros
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }
}