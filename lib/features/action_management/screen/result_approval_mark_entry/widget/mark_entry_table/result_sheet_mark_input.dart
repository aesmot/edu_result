import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

import '../../domain/models/mark_edit.dart';
import 'result_sheet_layout.dart';
import 'result_sheet_style.dart';

typedef MarkCellChanged = void Function(MarkCellKey key, String text);

/// Compact numeric input for one mark component.
///
/// Typing above [max] is rejected by [_MaxValueFormatter], so the field can
/// never show an invalid value; the validator is only a second safety net.
class ResultSheetMarkInput extends StatelessWidget {
  const ResultSheetMarkInput({
    super.key,
    required this.initialValue,
    required this.max,
    required this.onChanged,
  });

  final String initialValue;
  final num max;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ResultSheetLayout.inputHeight,
      child: TextFormField(
        initialValue: initialValue,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          _MaxValueFormatter(max),
        ],
        style: ResultSheetStyle.cell,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.inputBackground,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
          border: _border(AppColors.border),
          enabledBorder: _border(AppColors.border),
          focusedBorder: _border(AppColors.primary),
        ),
        onChanged: onChanged,
      ),
    );
  }

  static OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide(color: color),
    );
  }
}

class _MaxValueFormatter extends TextInputFormatter {
  const _MaxValueFormatter(this.max);

  final num max;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final value = num.tryParse(newValue.text);
    if (value != null && value > max) return oldValue;
    return newValue;
  }
}
