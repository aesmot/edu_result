import '../models/class_result_sheet.dart';
import '../models/mark_edit.dart';
import '../models/result_publish_status.dart';

/// Contract for loading the class-wise result sheet.
abstract class ResultRepository {
  /// Loads active students, class subjects and saved marks for one
  /// examination and class.
  Future<ClassResultSheet> getClassResultSheet({
    required int classId,
    required String examinationId,
  });

  /// Upserts the given marks for [examinationId].
  Future<void> saveMarks({
    required String examinationId,
    required List<MarkEntryInput> entries,
  });


  /// Returns the publish status for one exam + class.
  ///
  /// A class with no `result_status` row yet is reported as draft.
  Future<ResultPublishStatus> getPublishStatus({
    required int classId,
    required String examinationId,
  });

  /// Marks the class result as published. Admin only (enforced by RLS).
  Future<void> publishResult({
    required int classId,
    required String examinationId,
  });

}
