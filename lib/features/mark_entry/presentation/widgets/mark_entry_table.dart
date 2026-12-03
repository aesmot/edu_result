import 'package:material_ui/material_ui.dart';
import 'mark_entry_table_header.dart';

/// Student marks table with a horizontally scrollable layout.
class MarkEntryTable extends StatelessWidget {
  final bool showMcq;
  final bool showTheory;
  final bool showPractical;

  const MarkEntryTable({
    super.key,
    required this.showMcq,
    required this.showTheory,
    required this.showPractical,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 780,
            child: Column(
              children: [
                MarkEntryTableHeader(
                  showMcq: showMcq,
                  showTheory: showTheory,
                  showPractical: showPractical,
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
