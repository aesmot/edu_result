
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

/// Displays an individual student's result card from the class result table.
///
/// Uses the existing class result provider to avoid unnecessary data fetching
/// and automatically reflects changes to the administrator's grade scale.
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

class _StudentResultScreenState
    extends ConsumerState<StudentResultScreen> {
  /// Currently selected student. Navigation updates this value in place.
  late int _studentId = widget.studentId;

  /// Maximum time allowed to load institution details.
  static const Duration _fetchTimeout = Duration(seconds: 10);

  void _show(int studentId) {
    setState(() {
      _studentId = studentId;
    });
  }

  /// Builds the student's PDF result card and opens the system print dialog.
  ///
  /// If institution details have not been saved, the institution setup form
  /// is displayed before generating the PDF.
  Future<void> _print(ResultCardData data) async {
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

        if (institution == null) return;
      }

      final gradeScales = await ref.read(gradeScaleProvider.future);

      if (!mounted) return;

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
      // Reset the failed provider so a subsequent attempt can retry loading.
      if (mounted) {
        ref.invalidate(institutionProvider);
      }

      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('PDF তৈরি করা যায়নি: $error'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(
      classResultDetailProvider(widget.classId),
    );

    final institution = ref.watch(institutionProvider).value;

    // Resolve the currently selected examination.
    final examId = ref.watch(adminResultExamIdProvider);

    final examinations = ref.watch(examinationsProvider).value;

    final exam = examinations
        ?.where((item) => item.id == examId)
        .firstOrNull;

    // Combine examination name and academic year for the result card.
    final examLabel = exam == null
        ? ''
        : '${exam.name} (${exam.academicYear})';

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
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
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

  /// Builds the selected student's result card and navigation controls.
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

    // The selected student may no longer exist after the result reloads.
    if (data == null) {
      return Text(
        'Student not found in this class.',
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textMuted,
        ),
      );
    }

    final rows = detail.rows;

    final index = rows.indexWhere(
          (row) => row.student.studentId == _studentId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Previous/next student navigation and PDF printing.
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

        // Student's complete result card.
        ResultCardBody(
          data: data,
          institution: institution,
        ),
      ],
    );
  }
}
