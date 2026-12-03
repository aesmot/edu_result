import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/domain/services/grade_scale_validator.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/providers/grade_scale_provider.dart';
import 'package:result_management_system/features/action_management/screen/result_approval_mark_entry/domain/models/result_publish_status.dart';
import 'package:result_management_system/features/action_management/screen/result_approval_mark_entry/providers/result_provider.dart';

import '../../domain/models/class_result_summary.dart';
import '../../domain/services/class_result_calculator.dart';

/// Examination selected on the admin result overview.
class AdminResultExamNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? examinationId) => state = examinationId;
}

final adminResultExamIdProvider =
NotifierProvider.autoDispose<AdminResultExamNotifier, String?>(
  AdminResultExamNotifier.new,
);

/// Status and statistics of one class for the selected examination.
///
/// Statistics are computed only for published classes, so unpublished
/// classes cost a single small status query.
final classResultOverviewProvider =
FutureProvider.autoDispose.family<ClassResultOverview, int>(
      (ref, classId) async {
    final examinationId = ref.watch(adminResultExamIdProvider);
    if (examinationId == null) {
      return const ClassResultOverview(status: ResultPublishStatus.draft);
    }

    final repository = ref.watch(resultRepositoryProvider);
    final scalesFuture = ref.watch(gradeScaleProvider.future);

    final status = await repository.getPublishStatus(
      classId: classId,
      examinationId: examinationId,
    );
    if (!status.isPublished) return ClassResultOverview(status: status);

    final sheet = await repository.getClassResultSheet(
      classId: classId,
      examinationId: examinationId,
    );
    final passMark = GradeScaleValidator.passMark(await scalesFuture);
    if (passMark == null) {
      throw StateError('Grade scale has no passing grade. Check Grade Setup.');
    }

    return ClassResultOverview(
      status: status,
      summary: ClassResultCalculator.summarize(sheet, passPercent: passMark),
    );
  },
);

/// Student-wise result table data for one class and the selected exam.
final classResultDetailProvider =
FutureProvider.autoDispose.family<ClassResultDetail, int>(
      (ref, classId) async {
    final examinationId = ref.watch(adminResultExamIdProvider);
    if (examinationId == null) {
      throw StateError('Select an examination first.');
    }

    final scalesFuture = ref.watch(gradeScaleProvider.future);
    final sheet = await ref.watch(resultRepositoryProvider).getClassResultSheet(
      classId: classId,
      examinationId: examinationId,
    );

    final scales = await scalesFuture;
    final passMark = GradeScaleValidator.passMark(scales);
    if (passMark == null) {
      throw StateError('Grade scale has no passing grade. Check Grade Setup.');
    }

    return ClassResultDetail(
      subjects: sheet.subjects,
      rows: ClassResultCalculator.buildRows(
        sheet,
        passPercent: passMark,
        scales: scales,
      ),
    );
  },
);
