import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';
import 'package:result_management_system/features/examination/providers/examination_providers.dart';
import 'package:result_management_system/features/institution/domain/models/institution_info.dart';
import 'package:result_management_system/features/institution/providers/institution_providers.dart';
import 'package:result_management_system/shared/widgets/app_bar.dart';

import '../../../domain/models/class_result_summary.dart';
import '../../../domain/models/result_card_data.dart';
import '../../../domain/services/result_card_builder.dart';
import '../../../services/result_card_image_pdf_service.dart';
import '../../providers/admin_result_providers.dart';
import 'result_card_body.dart';
import 'result_card_nav_bar.dart';

/// Individual result card of one student, opened from the class result table.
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
  late int _studentId = widget.studentId;

  /// Captures only the marksheet, excluding navigation and print controls.
  final GlobalKey _resultCardBoundaryKey = GlobalKey();
  bool _isPreparingPrint = false;

  void _show(int studentId) => setState(() => _studentId = studentId);

  Future<void> _printResultCard() async {
    setState(() => _isPreparingPrint = true);

    try {
      // Rebuild at the full content width so horizontally scrollable marks
      // columns are included in the captured image, even on compact screens.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;

      await ResultCardImagePdfService.print(
        boundaryKey: _resultCardBoundaryKey,
        fileName: 'result-$_studentId.pdf',
      );
    } catch (error, stackTrace) {
      debugPrint('Student result PDF export failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF তৈরি করা যায়নি। আবার চেষ্টা করুন।'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPreparingPrint = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(classResultDetailProvider(widget.classId));
    final institution = ref.watch(institutionProvider).value;

    // Resolve the selected examination label from the existing provider.
    final examId = ref.watch(adminResultExamIdProvider);
    final matches = ref
        .watch(examinationsProvider)
        .value
        ?.where((exam) => exam.id == examId);
    final exam = (matches == null || matches.isEmpty) ? null : matches.first;
    final examLabel = [
      exam?.name,
      exam?.academicYear?.toString(),
    ].whereType<String>().where((value) => value.isNotEmpty).join(' ');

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

  Widget _buildResultCardBoundary(
    ResultCardData data,
    InstitutionInfo? institution,
  ) {
    return RepaintBoundary(
      key: _resultCardBoundaryKey,
      child: SizedBox(
        width: _isPreparingPrint ? AppBreakpoints.contentMaxWidth : null,
        child: ResultCardBody(data: data, institution: institution),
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

    // A refreshed class result may no longer contain the selected student.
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
        ResultCardNavBar(
          position: index + 1,
          total: rows.length,
          onPrevious: index > 0
              ? () => _show(rows[index - 1].student.studentId)
              : null,
          onNext: index < rows.length - 1
              ? () => _show(rows[index + 1].student.studentId)
              : null,
          onPrint: _printResultCard,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_isPreparingPrint)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: AppBreakpoints.contentMaxWidth,
              child: _buildResultCardBoundary(data, institution),
            ),
          )
        else
          _buildResultCardBoundary(data, institution),
      ],
    );
  }
}
