/// Text helpers used while filling the class result PDF.
class PdfTextFormat {
  PdfTextFormat._();

  /// Splits a subject name into two balanced lines at a space.
  ///
  /// Explicit line breaks make the column's intrinsic width equal to the
  /// longer line, so the heading always takes at most two lines and never
  /// breaks in the middle of a word. Single-word names stay on one line.
  /// Splits a subject name into three balanced lines.
  static String threeLines(String name) {
    final words = name.trim().split(RegExp(r'\s+'));

    if (words.length <= 2) return name;

    var bestFirst = 1;
    var bestSecond = 2;
    var bestLongest = name.runes.length;

    for (var i = 1; i < words.length - 1; i++) {
      for (var j = i + 1; j < words.length; j++) {
        final first = words.take(i).join(' ');
        final second = words.skip(i).take(j - i).join(' ');
        final third = words.skip(j).join(' ');

        final longest = [
          first.runes.length,
          second.runes.length,
          third.runes.length,
        ].reduce((a, b) => a > b ? a : b);

        if (longest < bestLongest) {
          bestLongest = longest;
          bestFirst = i;
          bestSecond = j;
        }
      }
    }

    final first = words.take(bestFirst).join(' ');
    final second = words.skip(bestFirst).take(bestSecond - bestFirst).join(' ');
    final third = words.skip(bestSecond).join(' ');

    return '$first\n$second\n$third';
  }

  /// Drops the decimal part for whole numbers (84.0 → 84); `--` when empty.
  static String number(num? value) {
    if (value == null) return '--';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }
}
