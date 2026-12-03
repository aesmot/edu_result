import '../models/grade_scale.dart';

/// Contract for reading and editing the admin-configured grade scale.
/// Implementations throw `GradeScaleException` on failure.
abstract class GradeScaleRepository {
  /// Fetch all grade scales ordered by minimum marks (highest first).
  Future<List<GradeScale>> getGradeScales();

  /// Update an existing grade scale.
  Future<void> updateGradeScale(GradeScale gradeScale);

  /// Update several rows. Not atomic: rows are written one by one.
  Future<void> updateGradeScales(List<GradeScale> gradeScales);
}
