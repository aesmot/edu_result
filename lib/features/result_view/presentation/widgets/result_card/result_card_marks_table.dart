import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

import '../../../domain/models/result_card_data.dart';
import 'result_card_marks_header.dart';
import 'result_card_marks_layout.dart';
import 'result_card_marks_row.dart';

/// Subject-wise marks table of one student's result card.
///
/// The subject column hugs the longest subject name and the table is centered
/// at its natural width. It scrolls sideways only when the card is narrower.
/// Mouse drag is enabled explicitly because Flutter disables it by default
/// on desktop and web.
class ResultCardMarksTable extends StatefulWidget {
  const ResultCardMarksTable({super.key, required this.data});

  final ResultCardData data;

  @override
  State<ResultCardMarksTable> createState() => _ResultCardMarksTableState();
}

class _ResultCardMarksTableState extends State<ResultCardMarksTable> {
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final componentCount = [data.showMcq, data.showWritten, data.showPractical]
        .where((shown) => shown)
        .length;

    // --- Column widths ---
    // The header label is measured too, so a class with only short subject
    // names still fits the word "Subject".
    final subjectWidth = ResultCardMarksLayout.subjectWidthFor(
      ['Subject', for (final line in data.lines) line.subject.name],
      MediaQuery.textScalerOf(context),
    );
    final tableWidth =
        subjectWidth + ResultCardMarksLayout.fixedWidth(componentCount);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: tableWidth),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: PointerDeviceKind.values.toSet(),
              ),
              child: Scrollbar(
                controller: _horizontalController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _horizontalController,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        // --- Header ---
                        ResultCardMarksHeader(
                          subjectWidth: subjectWidth,
                          showMcq: data.showMcq,
                          showWritten: data.showWritten,
                          showPractical: data.showPractical,
                        ),

                        // --- Subject rows ---
                        for (final line in data.lines)
                          ResultCardMarksRow(
                            key: ValueKey(line.subject.classSubjectId),
                            line: line,
                            subjectWidth: subjectWidth,
                            showMcq: data.showMcq,
                            showWritten: data.showWritten,
                            showPractical: data.showPractical,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
