import 'package:material_ui/material_ui.dart';

/// স্টুডেন্ট মার্কস টেবিলের কলাম হেডিং দেখানোর উইজেট
class MarkEntryTableHeader extends StatelessWidget {
  final bool showMcq;
  final bool showTheory;
  final bool showPractical;

  const MarkEntryTableHeader({
    super.key,
    required this.showMcq,
    required this.showTheory,
    required this.showPractical,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF4C9EEB),
            Color(0xFF6B4EE6),
          ],
        ),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 42,
            child: Text(
              'Roll',
              textAlign: TextAlign.center,
              style: _headerStyle,
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            width: 160,
            child: Text(
              'Student Name',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _headerStyle,
            ),
          ),
          if (showMcq) ...[
            const SizedBox(width: 6),
            const SizedBox(
              width: 58,
              child: Text(
                'MCQ',
                textAlign: TextAlign.center,
                style: _headerStyle,
              ),
            ),
          ],
          if (showTheory) ...[
            const SizedBox(width: 6),
            const SizedBox(
              width: 58,
              child: Text(
                'Theory',
                textAlign: TextAlign.center,
                style: _headerStyle,
              ),
            ),
          ],
          if (showPractical) ...[
            const SizedBox(width: 6),
            const SizedBox(
              width: 58,
              child: Text(
                'Practical',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _headerStyle,
              ),
            ),
          ],
          const SizedBox(width: 20),
          const SizedBox(
            width: 42,
            child: Text(
              'Total',
              textAlign: TextAlign.center,
              style: _headerStyle,
            ),
          ),
        ],
      ),
    );
  }
}

const _headerStyle = TextStyle(
  color: Colors.white,
  fontSize: 13,
  fontWeight: FontWeight.w900,
);
