

/// Typed error for grade scale load/save failures, with a user-readable message.
class GradeScaleException implements Exception {
  const GradeScaleException(this.message);

  final String message;

  @override
  String toString() => message;
}
