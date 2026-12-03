/// Size constants of the student result card PDF (A4 portrait).
///
/// Values are PDF points (1/72 inch). The page margin, border width and cell
/// padding are shared with the class result sheet through `PdfLayout`, so only
/// the sizes that belong to the card live here.
abstract final class ResultCardPdfLayout {
  // --- Font sizes ---
  static const double institutionFontSize = 20;
  static const double addressFontSize = 10;
  static const double badgeFontSize = 12;
  static const double examFontSize = 11;
  static const double bodyFontSize = 10;

  /// Smaller than [bodyFontSize] so the grade key stays a quiet side note.
  static const double keyFontSize = 8;

  // --- Marks table column widths ---
  // Only the subject column is flexible; it takes what the number columns
  // leave, so a long subject name wraps instead of widening the page.
  static const double fullWidth = 40;
  static const double componentWidth = 46;
  static const double totalWidth = 44;
  static const double highestWidth = 50;
  static const double gradeWidth = 40;
  static const double pointWidth = 40;

  // --- Header and grade key ---
  static const double badgePaddingH = 12;
  static const double badgePaddingV = 3;
  static const double badgeRadius = 3;

  /// Space between a header line and the next one (name, address, badge).
  static const double headerLineGap = 4;

  /// Horizontal space between the header and the grade key beside it.
  static const double keyGap = 12;
  static const double keyCellPaddingH = 6;
  static const double keyCellPaddingV = 2;

  // --- Student info and summary strips ---
  static const double stripPaddingH = 8;
  static const double stripPaddingV = 6;
  static const double stripRadius = 3;

  /// Horizontal space between the items of a strip.
  static const double stripItemGap = 16;

  // --- Vertical spacing ---
  /// Space between two blocks of the card (header, info, table, summary).
  static const double blockGap = 14;

  /// Room left above the signature lines for the actual signatures.
  static const double signatureTopGap = 56;

  /// Horizontal space between two signature slots.
  static const double signatureSlotGap = 24;
}
