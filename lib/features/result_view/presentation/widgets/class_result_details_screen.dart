
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/examination/providers/examination_providers.dart';
import 'package:result_management_system/features/result_view/presentation/widgets/result_card/student_result_screen.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../../shared/widgets/section_heading.dart';
import '../../../institution/presentation/widgets/institution_form_dialog.dart';
import '../../../institution/providers/institution_providers.dart';
import '../../services/class_result_pdf_builder.dart';

import '../providers/admin_result_providers.dart';
import 'class_result_table.dart';
import 'result_export/class_result_actions.dart';

/// Student-wise published result of one class for the selected examination.
class ClassResultDetailsScreen extends ConsumerWidget {
  const ClassResultDetailsScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  final int classId;
  final String className;

  /// Longest we wait for the saved institution details before showing an error.
  static const Duration _fetchTimeout = Duration(seconds: 10);

  /// Builds the class result PDF and opens the system print dialog.
  ///
  /// The header needs the institution details, so the setup form opens first
  /// when an admin has not saved them yet.
  Future<void> _print(BuildContext context, WidgetRef ref) async {
    // Captured before the awaits so errors are always shown, even if the
    // widget rebuilds while the PDF is being prepared.
    final messenger = ScaffoldMessenger.of(context);

    try {
      var institution = await ref
          .read(institutionProvider.future)
          .timeout(_fetchTimeout);

      if (institution == null) {
        if (!context.mounted) return;
        await InstitutionFormDialog.show(context, initial: null);
        institution = ref.read(institutionProvider).value;
        if (institution == null) return; // Form was cancelled.
      }

      final detail = await ref.read(classResultDetailProvider(classId).future);
      if (detail.rows.isEmpty) {
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(content: Text('No students found in this class.')),
          );
        return;
      }

      final examId = ref.read(adminResultExamIdProvider);
      final exams = await ref.read(examinationsProvider.future);
      final matches = exams.where((exam) => exam.id == examId);
      final examLabel = matches.isEmpty
          ? ''
          : '${matches.first.name} (${matches.first.academicYear})';

      // Non-null copy: `institution` is reassigned above, so the closure
      // below must not capture the nullable variable.
      final resolvedInstitution = institution;

      // --- TEMPORARY DIAGNOSTIC: separates "PDF build" from "print dialog" ---
      debugPrint('[PRINT] 1. build start');
      final bytes = await ClassResultPdfBuilder.build(
        institution: resolvedInstitution,
        examLabel: examLabel,
        className: className,
        detail: detail,
      );
      debugPrint('[PRINT] 2. build ok: ${bytes.length} bytes');

      await Printing.layoutPdf(
        name: 'Result_$className',
        format: PdfPageFormat.a4.landscape,
        onLayout: (_) async => bytes,
      );
      debugPrint('[PRINT] 3. layoutPdf ok');
    } catch (error, stackTrace) {
      debugPrint('[PRINT] failed: $error');
      debugPrintStack(stackTrace: stackTrace, maxFrames: 15);
      // Why: a failed institution load
      // Why: a failed institution load stays cached in the provider; reset it
      // so the next tap fetches again instead of replaying the old error.
      ref.invalidate(institutionProvider);
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('PDF তৈরি করা যায়নি: $error')),
        );
    }
  }

  /// Opens the institution form, pre-filled with the saved details if any.
  Future<void> _editInstitution(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final current = await ref
          .read(institutionProvider.future)
          .timeout(_fetchTimeout);
      if (!context.mounted) return;
      await InstitutionFormDialog.show(context, initial: current);
    } catch (error) {
      // Why: a failed load stays cached in the provider; reset it so the
      // next tap fetches again instead of replaying the old error.
      ref.invalidate(institutionProvider);
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('প্রতিষ্ঠানের তথ্য আনা যায়নি: $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(classResultDetailProvider(classId));

    return Scaffold(
      appBar: UserAppBar(),
      // The table grows with the subject count, so this screen deliberately
      // uses the full window width instead of the shared content limit.
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Heading + export actions ---
              LayoutBuilder(
                builder: (context, constraints) {
                  final heading = SectionHeading(
                    title: '$className STUDENT RESULTS',
                    icon: Icons.menu_book_rounded,
                  );

                  // Save PDF is wired in a later step.
                  final actions = ClassResultActions(
                    onPrint: () => _print(context, ref),
                    onSavePdf: null,
                    onEditInstitution: () => _editInstitution(context, ref),
                  );

                  // Narrow screens: actions drop below the heading.
                  if (constraints.maxWidth < AppBreakpoints.compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heading,
                        const SizedBox(height: AppSpacing.sm),
                        actions,
                      ],
                    );
                  }
                  return Row(
                    children: [Expanded(child: heading), actions],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // --- Result table (loading / error / empty / data) ---
              detailAsync.when(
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
                data: (detail) => detail.rows.isEmpty
                    ? Text(
                  'No students found in this class.',
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.textMuted),
                )
                    : ClassResultTable(
                  subjects: detail.subjects,
                  //Individual Student detail page

                  rows: detail.rows,
                  onStudentTap: (studentId) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StudentResultScreen(
                        classId: classId,
                        className: className,
                        studentId: studentId,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
