
import 'package:material_ui/material_ui.dart';

class TableHeader extends StatelessWidget {
  const TableHeader({super.key});

  static const Color headerColor = Color(0xFFF1F5F9);
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color textColor = Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: headerColor,
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: const [
          _HeaderCell(title: 'SL', width: 55),
          _HeaderCell(title: 'Roll', width: 75),
          _HeaderCell(title: 'Student Name', width: 160),
          _HeaderCell(title: 'বাংলা', width: 90),
          _HeaderCell(title: 'ইংরেজি', width: 90),
          _HeaderCell(title: 'গণিত', width: 90),
          _HeaderCell(title: 'কুরআন', width: 90),
          _HeaderCell(title: 'Total', width: 85),
          _HeaderCell(title: 'Grade', width: 75),
          _HeaderCell(title: 'GPA', width: 75),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String title;
  final double width;

  const _HeaderCell({
    required this.title,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(color: TableHeader.borderColor),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: TableHeader.textColor,
        ),
      ),
    );
  }
}
