import 'package:material_ui/material_ui.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';

import 'export_button.dart';

/// Print / Save PDF toolbar shown next to the class result heading.
///
/// The widget only renders buttons; it never builds a PDF itself. A `null`
/// callback disables the matching button (for example when the result is not
/// published yet). [onEditInstitution] is optional and hides the settings
/// icon when `null`, so non-admin users never see it.
class ClassResultActions extends StatelessWidget {
  const ClassResultActions({
    super.key,
    required this.onPrint,
    required this.onSavePdf,
    this.onEditInstitution,
    this.isPrinting = false,
    this.isSaving = false,
  });

  final VoidCallback? onPrint;
  final VoidCallback? onSavePdf;
  final VoidCallback? onEditInstitution;
  final bool isPrinting;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.end,
      children: [
        if (onEditInstitution != null)
          IconButton(
            onPressed: onEditInstitution,
            icon: const Icon(Icons.settings_outlined),
            color: AppColors.primary,
            tooltip: 'Edit institution info',
          ),
        ExportButton(
          label: 'Print',
          icon: Icons.print_outlined,
          isPrimary: false,
          isLoading: isPrinting,
          onPressed: onPrint,
        ),
        ExportButton(
          label: 'Save PDF',
          icon: Icons.picture_as_pdf_outlined,
          isLoading: isSaving,
          onPressed: onSavePdf,
        ),
      ],
    );
  }
}
