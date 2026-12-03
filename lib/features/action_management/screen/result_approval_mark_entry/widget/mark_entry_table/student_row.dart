

import 'package:material_ui/material_ui.dart';

class StudentRow extends StatelessWidget {
  const StudentRow({super.key});

  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color textColor = Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: const [
          _StudentCell(value: '01', width: 55),
          _StudentCell(value: '01', width: 75),
          _StudentCell(
            value: 'Student Name',
            width: 160,
            alignment: Alignment.centerLeft,
          ),
          _StudentCell(value: '80', width: 90),
          _StudentCell(value: '75', width: 90),
          _StudentCell(value: '90', width: 90),
          _StudentCell(value: '85', width: 90),
          _StudentCell(
            value: '330',
            width: 85,
            isBold: true,
          ),
          _StudentCell(
            value: 'A+',
            width: 75,
            isBold: true,
            textColor: Color(0xFF16A34A),
          ),
          _StudentCell(
            value: '5.00',
            width: 75,
            isBold: true,
          ),
        ],
      ),
    );
  }
}

class _StudentCell extends StatelessWidget {
  final String value;
  final double width;
  final Alignment alignment;
  final bool isBold;
  final Color? textColor;

  const _StudentCell({
    required this.value,
    required this.width,
    this.alignment = Alignment.center,
    this.isBold = false,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(),
        ),
      ),
      alignment: alignment,
      child: Text(
        value,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          color: textColor ?? StudentRow.textColor,
        ),
      ),
    );
  }
}
