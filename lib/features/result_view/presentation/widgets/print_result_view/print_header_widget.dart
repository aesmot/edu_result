import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:result_management_system/core/constant/app_colors.dart';

import '../../../services/pdf_service.dart';



class PrintHeaderWidget extends StatefulWidget {
  const PrintHeaderWidget({super.key});

  @override
  State<PrintHeaderWidget> createState() => _PrintHeaderWidgetState();
}

class _PrintHeaderWidgetState extends State<PrintHeaderWidget> {
  final _madrasahNameController = TextEditingController();
  final _madrasahAddressController = TextEditingController();
  final _examNameController = TextEditingController();
  final _classNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedHeaderInfo();
  }

  // আগে সেভ করা তথ্য থাকলে তা লোড করে ইনপুট বক্সে দেখাবে
  Future<void> _loadSavedHeaderInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _madrasahNameController.text =
          prefs.getString('madrasah_name') ?? 'দারুল উলুম ইসলামিয়া মাদরাসা';
      _madrasahAddressController.text =
          prefs.getString('madrasah_address') ?? 'ঢাকা, বাংলাদেশ';
      _examNameController.text =
          prefs.getString('exam_name') ?? 'বার্ষিক পরীক্ষা ২০২৬';
      _classNameController.text =
          prefs.getString('class_name') ?? 'Class 9';
    });
  }

  // ইনপুট দেওয়া তথ্যগুলো ফোনে সেভ করে রাখার ফাংশন
  Future<void> _saveHeaderInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('madrasah_name', _madrasahNameController.text.trim());
    await prefs.setString('madrasah_address', _madrasahAddressController.text.trim());
    await prefs.setString('exam_name', _examNameController.text.trim());
    await prefs.setString('class_name', _classNameController.text.trim());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('হেডার তথ্য সফলভাবে সেভ হয়েছে!')),
      );
    }
  }

  @override
  void dispose() {
    _madrasahNameController.dispose();
    _madrasahAddressController.dispose();
    _examNameController.dispose();
    _classNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PDF হেডার তথ্য সেটআপ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _madrasahNameController,
            decoration: const InputDecoration(
              labelText: 'মাদ্রাসার নাম',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _madrasahAddressController,
            decoration: const InputDecoration(
              labelText: 'মাদ্রাসার ঠিকানা',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _examNameController,
                  decoration: const InputDecoration(
                    labelText: 'পরীক্ষার নাম',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _classNameController,
                  decoration: const InputDecoration(
                    labelText: 'শ্রেণি',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              // তথ্য সেভ করার বাটন
              OutlinedButton.icon(
                onPressed: _saveHeaderInfo,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Info'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF5B61D6),
                  side: const BorderSide(color: Color(0xFF5B61D6)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              // ইনপুট দেওয়া তথ্য দিয়ে PDF Preview দেখার বাটন
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryGradientStart,
                      AppColors.primaryGradientEnd,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _saveHeaderInfo(); // প্রিভিউ দেখার আগে অটো সেভ করে নেবে
                    if (!context.mounted) return;
                    await PdfService.showPdfPreview(
                      context: context,
                      className: _classNameController.text,
                      examName: _examNameController.text,
                      madrasahName: _madrasahNameController.text,
                      madrasahAddress: _madrasahAddressController.text,
                      totalStudents: 50,
                      passed: 45,
                      failed: 5,
                      passRate: 90.0,
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text(
                    'Preview PDF Sheet',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
