
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class MarkEntrySubjectCell extends StatelessWidget {
  final String initialValue;
  final double width;
  final ValueChanged<String>? onChanged;
  final int? maxMarks;

  const MarkEntrySubjectCell({
    super.key,
    this.initialValue = '',
    this.width = 90,
    this.onChanged,
    this.maxMarks,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Color(0xFFE2E8F0)),
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        height: 34,
        child: TextFormField(
          initialValue: initialValue,
          textAlign: TextAlign.center,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'^\d*\.?\d*'),
            ),
          ],
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF334155),
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 6,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                color: Color(0xFF4C9EEB),
              ),
            ),
          ),
          onChanged: (value) {
            if (maxMarks != null &&
                value.isNotEmpty &&
                (double.tryParse(value) ?? 0) > maxMarks!) {
              return;
            }

            onChanged?.call(value);
          },
        ),
      ),
    );
  }
}
