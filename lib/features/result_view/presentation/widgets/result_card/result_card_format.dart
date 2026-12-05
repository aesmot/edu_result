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

  /// Bangla ordinals of 1–10, each with its own irregular ending.
  static const Map<int, String> _smallOrdinals = {
    1: '১ম',
    2: '২য়',
    3: '৩য়',
    4: '৪র্থ',
    5: '৫ম',
    6: '৬ষ্ঠ',
    7: '৭ম',
    8: '৮ম',
    9: '৯ম',
    10: '১০ম',
  };

  /// [number] as a Bangla ordinal: 1 → "১ম", 5 → "৫ম", 12 → "১২শ",
  /// 25 → "২৫তম".
  ///
  /// 1–10 have their own forms, 11–18 end in "শ" and anything above ends in
  /// "তম". A number below 1 has no ordinal, so it is shown as plain digits.
  static String ordinal(int number) {
    final small = _smallOrdinals[number];
    if (small != null) return small;

    final digits = banglaDigits('$number');
    if (number < 1) return digits;
    return number <= 18 ? '${digits}শ' : '${digits}তম';
  }

  /// The class as a Bangla ordinal: "Class 1" → "১ম", "Class 2" → "২য়".
  ///
  /// A class name without a number (e.g. "Nursery") is returned unchanged, so
  /// the field is never blank.
  static String classOrdinal(String className) {
    final match = RegExp(r'\d+').firstMatch(className);
    if (match == null) return className;

    final digits = match.group(0)!;
    final number = int.tryParse(digits);
    return number == null ? banglaDigits(digits) : ordinal(number);
  }

  static const int _asciiZero = 0x30;

  /// Unicode code point of the Bangla digit zero "০"; the other nine follow it.
  static const int _banglaZero = 0x09E6;

  /// Swaps English digits (0-9) for Bangla digits (০-৯) in [input]; every
  /// other character is left as it is.
  ///
  /// Display only: the stored value is never changed, so lookups and sorting
  /// keep working on the original text.
  static String banglaDigits(String input) {
    return input.replaceAllMapped(
      RegExp('[0-9]'),
          (match) => String.fromCharCode(
        _banglaZero + match[0]!.codeUnitAt(0) - _asciiZero,
      ),
    );
  }
}