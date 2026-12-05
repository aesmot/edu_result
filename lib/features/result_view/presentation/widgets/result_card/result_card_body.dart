import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/features/institution/domain/models/institution_info.dart';

import '../../../domain/models/result_card_data.dart';
import 'result_card_grade_scale.dart';
import 'result_card_header.dart';
import 'result_card_marks_table.dart';
import 'result_card_signature.dart';
import 'result_card_student_info.dart';
import 'result_card_summary.dart';

/// The printable sheet of one student: header, info, marks, summary and
/// signatures stacked in a bordered card.
class ResultCardBody extends StatelessWidget {
  const ResultCardBody({
    super.key,
    required this.data,
    required this.institution,
  });

  final ResultCardData data;

  /// `null` until an admin has saved the institution details.
  final InstitutionInfo? institution;

  @override
  Widget build(BuildContext context) {
    final student = data.row.student;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- Header, student and grade scale ---
          // Why: the grade key is the tallest item. On a wide card the student
          // strip moves into the free space under the header, beside the key;
          // on a phone everything stacks, since there is no room beside it.
          LayoutBuilder(
            builder: (context, constraints) {
              final header = ResultCardHeader(
                institution: institution,
                examLabel: data.examLabel,
              );
              final studentInfo = ResultCardStudentInfo(
                name: student.name,
                className: data.className,
                roll: student.roll,
              );

              if (constraints.maxWidth < AppBreakpoints.compact) {
                return Column(
                  children: [
                    header,
                    const SizedBox(height: AppSpacing.sm),
                    const ResultCardGradeScale(),
                    const SizedBox(height: AppSpacing.md),
                    studentInfo,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // --- Header, centred on the whole card ---
                        Row(
                          children: [
                            // Why: an invisible copy of the key keeps the
                            // header centred on the card however wide the key
                            // grows. heightFactor 0 gives it the key's width
                            // but no height, so it cannot stretch this row.
                            const Align(
                              alignment: Alignment.topLeft,
                              heightFactor: 0,
                              child: Visibility(
                                visible: false,
                                maintainSize: true,
                                maintainAnimation: true,
                                maintainState: true,
                                child: ResultCardGradeScale(),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: header),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // --- Student ---
                        studentInfo,
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  const ResultCardGradeScale(),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md + AppSpacing.lg),

          // --- Marks ---
          ResultCardMarksTable(data: data),
          const SizedBox(height: AppSpacing.md + AppSpacing.lg),

          // --- Summary and signatures ---
          ResultCardSummary(data: data),
          ResultCardSignature(principalName: institution?.principalName),
        ],
      ),
    );
  }
}