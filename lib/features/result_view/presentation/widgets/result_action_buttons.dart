import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
// ১. এখানে PdfService ইমপোর্ট করা হলো (আপনার ফোল্ডার পাথ অনুযায়ী মিলিয়ে নেবেন)

import '../../services/pdf_service.dart';

class ResultActionButtons extends StatelessWidget {
  const ResultActionButtons({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.primaryGradientStart,
                AppColors.primaryGradientEnd,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGradientEnd.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            // ২. এখানে ফাঁকা onPressed: () {} এর জায়গায় নিচের কোডটি বসানো হলো
            onPressed: () async {
              await PdfService.showPdfPreview(
                context: context, // context পাস করতে হবে
                className: 'Class 9',
                examName: 'বার্ষিক পরীক্ষা ২০২৬',
                madrasahName: ' গয়েজউদ্দিন মহিলা ফাজিল মাদরাসা',
                madrasahAddress: 'ঢাকা, বাংলাদেশ',
                totalStudents: 50,
                passed: 45,
                failed: 5,
                passRate: 90.0,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 15,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Download PDF Sheet',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _showMessage(
            context,
            'Edit Marks navigation will be connected later.',
          ),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Marks'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF5B61D6),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
            ),
            side: const BorderSide(
              color: Color(0xFF5B61D6),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
        ),
      ],
    );
  }
}
