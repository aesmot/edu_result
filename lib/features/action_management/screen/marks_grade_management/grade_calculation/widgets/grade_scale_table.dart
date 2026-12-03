

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../domain/models/grade_scale.dart';

/// Text controllers for one editable grade row.
/// Created and disposed by the owning screen state, never by the table.
class GradeScaleRowControllers {
  GradeScaleRowControllers.fromGrade(GradeScale grade)
      : min = TextEditingController(text: grade.minMarks.toString()),
        max = TextEditingController(text: grade.maxMarks.toString()),
        point = TextEditingController(text: grade.gradePoint.toStringAsFixed(2));

  final TextEditingController min;
  final TextEditingController max;
  final TextEditingController point;

  void dispose() {
    min.dispose();
    max.dispose();
    point.dispose();
  }
}

/// Grade table that shows plain text in view mode and number inputs in edit mode.
class GradeScaleTable extends StatelessWidget {
  const GradeScaleTable({
    super.key,
    required this.grades,
    required this.isEditing,
    required this.controllers,
  });

  final List<GradeScale> grades;
  final bool isEditing;
  final Map<String, GradeScaleRowControllers> controllers;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _TableHeader(),
        const Divider(height: AppSpacing.md, color: AppColors.border),
        for (final grade in grades)
          _GradeRow(
            key: ValueKey(grade.id),
            grade: grade,
            controllers: isEditing ? controllers[grade.id] : null,
          ),
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Expanded(flex: 2, child: Text('Grade', style: style)),
        Expanded(flex: 3, child: Text('Minimum (%)', style: style)),
        Expanded(flex: 3, child: Text('Maximum (%)', style: style)),
        Expanded(flex: 3, child: Text('Point', style: style)),
      ],
    );
  }
}

class _GradeRow extends StatelessWidget {
  const _GradeRow({super.key, required this.grade, required this.controllers});

  final GradeScale grade;

  /// Non-null only in edit mode.
  final GradeScaleRowControllers? controllers;

  @override
  Widget build(BuildContext context) {
    final editable = controllers;
    final textStyle =
    AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              grade.grade,
              style: textStyle.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          _cell(
            child: editable == null
                ? Text('${grade.minMarks}', style: textStyle)
                : _NumberField(controller: editable.min, allowDecimal: false),
          ),
          _cell(
            child: editable == null
                ? Text('${grade.maxMarks}', style: textStyle)
                : _NumberField(controller: editable.max, allowDecimal: false),
          ),
          _cell(
            child: editable == null
                ? Text(grade.gradePoint.toStringAsFixed(2), style: textStyle)
                : _NumberField(controller: editable.point, allowDecimal: true),
          ),
        ],
      ),
    );
  }

  Widget _cell({required Widget child}) {
    return Expanded(
      flex: 3,
      child: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: child,
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.allowDecimal});

  final TextEditingController controller;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      inputFormatters: [
        allowDecimal
            ? FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))
            : FilteringTextInputFormatter.digitsOnly,
      ],
      style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary),
      ),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.sm),
    borderSide: BorderSide(color: color),
  );
}
