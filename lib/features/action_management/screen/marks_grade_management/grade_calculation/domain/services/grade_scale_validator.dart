import '../models/grade_scale.dart';

/// Pure business rules for a grade scale. No Flutter or Supabase imports.
class GradeScaleValidator {
  GradeScaleValidator._();

  static const int maxPercent = 100;

  /// Returns human-readable errors; an empty list means the scale is valid.
  ///
  /// The DB stores integer bounds, so contiguity is checked as
  /// `lower.max + 1 == upper.min`. Decimal percentages (e.g. 79.5) are handled
  /// by the calculator using `percent >= min`, not by `max`.
  static List<String> validate(List<GradeScale> scales) {
    if (scales.isEmpty) return const ['Grade scale is empty.'];

    final errors = <String>[];
    final sorted = [...scales]
      ..sort((a, b) => b.minMarks.compareTo(a.minMarks));

    // --- Per-row rules ---
    for (final s in sorted) {
      if (s.minMarks > s.maxMarks) {
        errors.add('${s.grade}: minimum cannot be greater than maximum.');
      }
      if (s.minMarks < 0 || s.maxMarks > maxPercent) {
        errors.add('${s.grade}: range must stay within 0 to $maxPercent.');
      }
      if (s.gradePoint < 0) {
        errors.add('${s.grade}: point cannot be negative.');
      }
    }

    // --- Whole-scale rules ---
    if (sorted.first.maxMarks != maxPercent) {
      errors.add('Top grade (${sorted.first.grade}) must end at $maxPercent.');
    }
    if (sorted.last.minMarks != 0) {
      errors.add('Lowest grade (${sorted.last.grade}) must start at 0.');
    }
    for (var i = 0; i < sorted.length - 1; i++) {
      final upper = sorted[i];
      final lower = sorted[i + 1];
      if (lower.maxMarks + 1 != upper.minMarks) {
        errors.add(
          '${lower.grade} and ${upper.grade} must be continuous (no gap or overlap).',
        );
      }
      if (lower.gradePoint > upper.gradePoint) {
        errors.add('${lower.grade} cannot have a higher point than ${upper.grade}.');
      }
    }
    return errors;
  }

  /// Lowest percentage that still earns a grade point above zero (the pass mark).
  /// Returns null when no passing grade exists.
  static int? passMark(List<GradeScale> scales) {
    final passing = scales.where((s) => s.gradePoint > 0);
    if (passing.isEmpty) return null;
    return passing.map((s) => s.minMarks).reduce((a, b) => a < b ? a : b);
  }
}
