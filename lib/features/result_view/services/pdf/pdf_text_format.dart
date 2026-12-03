/// Text helpers used while filling the class result PDF.
class PdfTextFormat {
  PdfTextFormat._();

  /// Splits a subject name into two balanced lines at a space.
  ///
  /// Explicit line breaks make the column's intrinsic width equal to the
  /// longer line, so the heading always takes at most two lines and never
  /// breaks in the middle of a word. Single-word names stay on one line.
  static String twoLines(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length < 2) return name;

    var bestIndex = 1;
    var bestLongest = name.length;
    for (var i = 1; i < words.length; i++) {
      final first = words.take(i).join(' ').runes.length;
      final second = words.skip(i).join(' ').runes.length;
      final longest = first > second ? first : second;
      if (longest < bestLongest) {
        bestLongest = longest;
        bestIndex = i;
      }
    }

    final head = words.take(bestIndex).join(' ');
    final tail = words.skip(bestIndex).join(' ');
    return '$head\n$tail';
  }

  /// Drops the decimal part for whole numbers (84.0 → 84); `--` when empty.
  static String number(num? value) {
    if (value == null) return '--';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }
}
