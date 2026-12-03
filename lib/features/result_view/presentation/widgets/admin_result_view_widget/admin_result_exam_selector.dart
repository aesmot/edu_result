import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/features/action_management/screen/result_approval_mark_entry/widget/result_exam_dropdown.dart';

import '../../providers/admin_result_providers.dart';

/// Examination dropdown that drives the class-wise overview below it.
class AdminResultExamSelector extends ConsumerWidget {
  const AdminResultExamSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ResultExamDropdown(
      selectedExamId: ref.watch(adminResultExamIdProvider),
      onChanged: ref.read(adminResultExamIdProvider.notifier).select,
    );
  }
}
