import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/action_management/screen/marks_grade_management/grade_calculation/providers/grade_scale_provider.dart';
import 'package:result_management_system/features/examination/providers/examination_providers.dart';
import 'package:result_management_system/features/institution/domain/models/institution_info.dart';
import 'package:result_management_system/features/institution/presentation/widgets/institution_form_dialog.dart';
import 'package:result_management_system/features/institution/providers/institution_providers.dart';
import 'package:result_management_system/features/result_view/domain/models/result_card_data.dart';
import 'package:result_management_system/features/result_view/presentation/widgets/result_card/result_card_body.dart';
import 'package:result_management_system/features/result_view/presentation/widgets/result_card/result_card_nav_bar.dart';
import 'package:result_management_system/features/result_view/services/result_card_pdf_builder.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../domain/models/class_result_summary.dart';
import '../../../domain/services/result_card_builder.dart';
import '../../providers/admin_result_providers.dart';

/// Individual result card of one student, opened from the class result table.
///
/// It watches the same [classResultDetailProvider] as the table, so the card
/// never refetches and follows the admin's grade scale automatically.
class StudentResultScreen extends ConsumerStatefulWidget {
  const StudentResultScreen({
    super.key,
    required this.classId,
    required this.className,
    required this.studentId,
  });

  final int classId;
  final String className;
  final int studentId;

  @override
  ConsumerState<StudentResultScreen> createState() =>
      _StudentResultScreenState();
}

class _StudentResultScreenState extends ConsumerState<StudentResultScreen> {
  /// Student currently shown; the prev / next arrows change it in place.
  late int _studentId = widget.studentId;

  void _show(int studentId) => setState(() => _studentId = studentId);

  /// Longest we wait for the saved institution details before showing an error.
  static const Duration _fetchTimeout = Duration(seconds: 10);

  /// Builds the PDF of the shown card and opens the system print dialog.
  ///
  /// The header needs the institution details, so the setup form opens first
  /// when an admin has not saved them yet.
  Future<void> _print(ResultCardData data) async {
    // Captured before the awaits so errors are always shown, even if the
    // widget rebuilds while the PDF is being prepared.
    final messenger = ScaffoldMessenger.of(context);

    try {
      var institution = await ref
          .read(institutionProvider.future)
          .timeout(_fetchTimeout);
      if (!mounted) return;

      if (institution == null) {
        await InstitutionFormDialog.show(context, initial: null);
        if (!mounted) return;
        institution = ref.read(institutionProvider).value;
        if (institution == null) return; // Form was cancelled.
      }

      final gradeScales = await ref.read(gradeScaleProvider.future);
      if (!mounted) return;

      // Non-null copy: `institution` is reassigned above, so the closure
      // below must not capture the nullable variable.
      final resolvedInstitution = institution;
      await Printing.layoutPdf(
        name: 'Result_${data.className}_${data.row.student.roll}',
        format: PdfPageFormat.a4,
        onLayout: (_) => ResultCardPdfBuilder.build(
          institution: resolvedInstitution,
          data: data,
          gradeScales: gradeScales,
        ),
      );
    } catch (error) {
      // Why: a failed institution load stays cached in the provider; reset it
      // so the next tap fetches again instead of replaying the old error.
      if (mounted) ref.invalidate(institutionProvider);
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('PDF তৈরি করা যায়নি: $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(classResultDetailProvider(widget.classId));
    final institution = ref.watch(institutionProvider).value;

    // --- Selected examination ---
    final examId = ref.watch(adminResultExamIdProvider);
    final matches = ref
        .watch(examinationsProvider)
        .value
        ?.where((exam) => exam.id == examId);
    final exam = (matches == null || matches.isEmpty) ? null : matches.first;

    // Why: the card header shows name and year as one label, e.g.
    // "Annual Exam (2026)"; empty until the examination list has loaded.
    final examLabel =
    exam == null ? '' : '${exam.name} (${exam.academicYear})';

    return Scaffold(
      appBar: UserAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.contentMaxWidth,
              ),
              child: detailAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stackTrace) => Text(
                  'ত্রুটি: $error',
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.error),
                ),
                data: (detail) => _buildCard(
                  detail,
                  institution: institution,
                  examLabel: examLabel,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
      ClassResultDetail detail, {
        required InstitutionInfo? institution,
        required String examLabel,
      }) {
    final data = ResultCardBuilder.build(
      detail,
      studentId: _studentId,
      className: widget.className,
      examLabel: examLabel,
    );
    // Why: the class result can reload (for example after a grade scale
    // edit), so the student may no longer be in it.
    if (data == null) {
      return Text(
        'Student not found in this class.',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
      );
    }

    final rows = detail.rows;
    final index = rows.indexWhere((row) => row.student.studentId == _studentId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // --- Prev / next and print ---
        ResultCardNavBar(
          position: index + 1,
          total: rows.length,
          onPrevious: index > 0
              ? () => _show(rows[index - 1].student.studentId)
              : null,
          onNext: index < rows.length - 1
              ? () => _show(rows[index + 1].student.studentId)
              : null,
          onPrint: () => _print(data),
        ),
        const SizedBox(height: AppSpacing.sm),

        // --- The result card ---
        ResultCardBody(data: data, institution: institution),
      ],
    );
  }
}