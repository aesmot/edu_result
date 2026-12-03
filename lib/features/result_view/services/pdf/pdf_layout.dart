/// Size constants shared by every part of the class result PDF.
///
/// Values are PDF points (1/72 inch). Kept in one place so a spacing or font
/// change never needs edits in several files.
class PdfLayout {
  PdfLayout._();

  // --- Page ---
  static const double pageMargin = 24;

  // --- Font sizes ---
  static const double titleFontSize = 26;
  static const double addressFontSize = 13;
  static const double subtitleFontSize = 12;
  static const double bodyFontSize = 8;

  // --- Table ---
  static const double borderWidth = 0.5;
  static const double rollColumnWidth = 30;
  static const double cellPaddingH = 3;
  static const double cellPaddingV = 4;

  // --- Vertical spacing ---
  static const double sectionGap = 12;

  /// Space between the "Result Sheet | exam | class" line and the table.
  static const double tableTopGap = 24;

  static const double signatureTopGap = 36;

  // --- Signatures ---
  static const double signatureLineWidth = 140;
  static const double principalNameGap = 10;

  /// Horizontal space between the two signature blocks.
  static const double signatureGap = 160;
}
