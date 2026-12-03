/// Number formatting shared by the result card widgets.
abstract final class ResultCardFormat {
  /// Drops the decimal part for whole numbers (84.0 → 84); `--` when [value]
  /// is `null`, which means "not entered".
  static String number(num? value) {
    if (value == null) return '--';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }
}
