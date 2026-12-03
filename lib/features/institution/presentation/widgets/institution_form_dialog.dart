import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../../domain/models/institution_info.dart';
import '../../providers/institution_providers.dart';
/// Form dialog to enter or edit the institution details.
///
/// Used both for the first-time setup and for later edits; pass [initial] to
/// pre-fill the fields. Open it with [show], which returns `true` only when
/// the details were saved.
class InstitutionFormDialog extends ConsumerStatefulWidget {
  const InstitutionFormDialog({super.key, this.initial});

  final InstitutionInfo? initial;

  static Future<bool> show(
      BuildContext context, {
        InstitutionInfo? initial,
      }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => InstitutionFormDialog(initial: initial),
    );
    return saved ?? false;
  }

  @override
  ConsumerState<InstitutionFormDialog> createState() =>
      _InstitutionFormDialogState();
}

class _InstitutionFormDialogState extends ConsumerState<InstitutionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _principalController;

  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name);
    _addressController = TextEditingController(text: widget.initial?.address);
    _principalController =
        TextEditingController(text: widget.initial?.principalName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _principalController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    final info = InstitutionInfo(
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      principalName: _principalController.text.trim(),
    );

    try {
      await ref.read(institutionProvider.notifier).save(info);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = 'সেভ করা যায়নি: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('প্রতিষ্ঠানের তথ্য'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppBreakpoints.compact),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // --- Fields ---
                _field(
                  controller: _nameController,
                  label: 'প্রতিষ্ঠানের নাম',
                  required: true,
                  autofocus: true,
                ),
                const SizedBox(height: AppSpacing.md),
                _field(controller: _addressController, label: 'ঠিকানা'),
                const SizedBox(height: AppSpacing.md),
                _field(
                  controller: _principalController,
                  label: 'অধ্যক্ষের নাম',
                  isLast: true,
                ),

                // --- Save error ---
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('বাতিল'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? SizedBox.square(
            dimension: AppIconSize.sm,
            child: CircularProgressIndicator(
              strokeWidth: AppSpacing.xs / 2,
            ),
          )
              : const Text('সেভ করুন'),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    bool required = false,
    bool autofocus = false,
    bool isLast = false,
  }) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      enabled: !_isSaving,
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      onFieldSubmitted: isLast ? (_) => _submit() : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      validator: required
          ? (value) =>
      (value == null || value.trim().isEmpty) ? 'নাম লিখুন' : null
          : null,
    );
  }
}
