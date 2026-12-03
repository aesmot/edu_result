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
          // --- Header ---
          // --- Header and grade scale ---
          // Why: the key sits at the right of the header on a wide card and
          // drops below it on a phone, where there is no room beside it.
          LayoutBuilder(
            builder: (context, constraints) {
              final header = ResultCardHeader(
                institution: institution,
                examLabel: data.examLabel,
              );
              if (constraints.maxWidth < AppBreakpoints.compact) {
                return Column(
                  children: [
                    header,
                    const SizedBox(height: AppSpacing.sm),
                    const ResultCardGradeScale(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: header),
                  const SizedBox(width: AppSpacing.md),
                  const ResultCardGradeScale(),
                ],
              );
            },
          ),


          const SizedBox(height: AppSpacing.md),

          // --- Student ---
          ResultCardStudentInfo(
            name: student.name,
            className: data.className,
            roll: student.roll,
          ),
          const SizedBox(height: AppSpacing.md+ AppSpacing.lg),

          // --- Marks ---
          ResultCardMarksTable(data: data),
          const SizedBox(height: AppSpacing.md+ AppSpacing.lg),

          // --- Summary and signatures ---
          ResultCardSummary(data: data),
          ResultCardSignature(principalName: institution?.principalName),
        ],
      ),
    );
  }
}
