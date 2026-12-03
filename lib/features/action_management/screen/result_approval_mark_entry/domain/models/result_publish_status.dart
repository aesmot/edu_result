/// Lifecycle of a class result for one examination.
///
/// Mirrors the `status` check constraint on `result_status`.
enum ResultPublishStatus {
  draft,
  pending,
  approved,
  published;

  /// Parses the database value; a missing row or unknown value is [draft].
  static ResultPublishStatus fromDb(String? value) {
    return ResultPublishStatus.values.firstWhere(
          (status) => status.name == value,
      orElse: () => ResultPublishStatus.draft,
    );
  }

  bool get isPublished => this == ResultPublishStatus.published;
}
