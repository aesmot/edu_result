

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:result_management_system/core/constant/app_colors.dart';
import 'package:result_management_system/core/constant/app_spacing.dart';
import 'package:result_management_system/core/constant/app_text_styles.dart';

import '../domain/models/grade_scale.dart';
import '../domain/services/grade_scale_validator.dart';
import '../providers/grade_scale_provider.dart';
import '../widgets/grade_scale_table.dart';

/// Admin screen to view and edit the grade scale stored in Supabase.
class GradeCalculationScreen extends ConsumerStatefulWidget {
  const GradeCalculationScreen({super.key});

  @override
  ConsumerState<GradeCalculationScreen> createState() =>
      _GradeCalculationScreenState();
}

class _GradeCalculationScreenState
    extends ConsumerState<GradeCalculationScreen> {
  /// Row controllers keyed by grade id. Only attached to the tree in edit mode;
  /// replaced on the next edit start and disposed with the screen.
  final Map<String, GradeScaleRowControllers> _controllers = {};
  List<String> _errors = const [];
  bool _isSaving = false;

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  // --- Edit lifecycle ---

  void _disposeControllers() {
    for (final controllers in _controllers.values) {
      controllers.dispose();
    }
    _controllers.clear();
  }

  void _startEditing(List<GradeScale> grades) {
    _disposeControllers();
    for (final grade in grades) {
      _controllers[grade.id] = GradeScaleRowControllers.fromGrade(grade);
    }
    setState(() => _errors = const []);
    ref.read(gradeScaleEditModeProvider.notifier).startEditing();
  }

  void _cancelEditing() {
    ref.read(gradeScaleEditModeProvider.notifier).cancelEditing();
    setState(() => _errors = const []);
  }

  bool _isDirty(List<GradeScale> grades) {
    for (final grade in grades) {
      final c = _controllers[grade.id];
      if (c == null) continue;
      if (int.tryParse(c.min.text.trim()) != grade.minMarks ||
          int.tryParse(c.max.text.trim()) != grade.maxMarks ||
          double.tryParse(c.point.text.trim()) != grade.gradePoint) {
        return true;
      }
    }
    return false;
  }

  Future<void> _handleBack() async {
    if (_isSaving) return;
    final grades = ref.read(gradeScaleProvider).value ?? const <GradeScale>[];
    if (!_isDirty(grades)) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await _confirmDiscard();
    if (!mounted) return;
    if (discard == true) Navigator.of(context).pop();
  }

  Future<bool?> _confirmDiscard() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits to the grade scale are not saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  // --- Save ---

  /// Reads the text fields into models. Validation runs only when every field
  /// parses, so the user first fixes empty inputs, then range problems.
  ({List<GradeScale> scales, List<String> errors}) _collectEdits(
      List<GradeScale> original,
      ) {
    final errors = <String>[];
    final edited = <GradeScale>[];

    for (final grade in original) {
      final c = _controllers[grade.id];
      if (c == null) {
        edited.add(grade);
        continue;
      }
      final min = int.tryParse(c.min.text.trim());
      final max = int.tryParse(c.max.text.trim());
      final point = double.tryParse(c.point.text.trim());
      if (min == null || max == null || point == null) {
        errors.add('${grade.grade}: fill in all three fields.');
        edited.add(grade);
        continue;
      }
      edited.add(grade.copyWith(minMarks: min, maxMarks: max, gradePoint: point));
    }

    if (errors.isEmpty) errors.addAll(GradeScaleValidator.validate(edited));
    return (scales: edited, errors: errors);
  }

  Future<void> _save(List<GradeScale> original) async {
    final result = _collectEdits(original);
    if (result.errors.isNotEmpty) {
      setState(() => _errors = result.errors);
      return;
    }

    setState(() {
      _errors = const [];
      _isSaving = true;
    });

    try {
      await ref.read(gradeScaleProvider.notifier).saveGradeScales(result.scales);
      if (!mounted) return;
      ref.read(gradeScaleEditModeProvider.notifier).finishEditing();
      _showMessage('Grade scale saved', isError: false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errors = [error.toString()]);
      _showMessage('Save failed', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // --- Build ---

  @override
  Widget build(BuildContext context) {
    final gradesAsync = ref.watch(gradeScaleProvider);
    final isEditing = ref.watch(gradeScaleEditModeProvider);

    return PopScope(
      canPop: !isEditing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          title: Text(
            'Grade Calculation',
            style: AppTypography.h3.copyWith(color: AppColors.textPrimary),
          ),
          backgroundColor: AppColors.cardBackground,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        body: gradesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ErrorState(
            message: error.toString(),
            onRetry: () =>
                ref.read(gradeScaleProvider.notifier).refreshGrades(),
          ),
          data: (grades) => grades.isEmpty
              ? _EmptyState(
            onRetry: () =>
                ref.read(gradeScaleProvider.notifier).refreshGrades(),
          )
              : _buildContent(grades, isEditing),
        ),
      ),
    );
  }

  Widget _buildContent(List<GradeScale> grades, bool isEditing) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
        const BoxConstraints(maxWidth: AppBreakpoints.contentMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: AppSpacing.md),
              _buildCard(grades, isEditing),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Grade Scale',
          style: AppTypography.h3.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Manage grade ranges and grade points',
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildCard(List<GradeScale> grades, bool isEditing) {
    return Card(
      color: AppColors.cardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardHeader(grades, isEditing),
            const SizedBox(height: AppSpacing.md),
            if (_errors.isNotEmpty) ...[
              _ErrorBanner(errors: _errors),
              const SizedBox(height: AppSpacing.md),
            ],
            GradeScaleTable(
              grades: grades,
              isEditing: isEditing,
              controllers: _controllers,
            ),
            const Divider(height: AppSpacing.lg, color: AppColors.border),
            _buildFooter(grades, isEditing),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader(List<GradeScale> grades, bool isEditing) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        Text(
          'Grade Scale',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (isEditing)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: _isSaving ? null : _cancelEditing,
                child: const Text('Cancel'),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: _isSaving ? null : () => _save(grades),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                icon: _isSaving
                    ? const SizedBox(
                  width: AppIconSize.sm,
                  height: AppIconSize.sm,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.check, size: AppIconSize.sm),
                label: const Text('Save'),
              ),
            ],
          )
        else
          OutlinedButton.icon(
            onPressed: () => _startEditing(grades),
            icon: const Icon(Icons.edit_outlined, size: AppIconSize.sm),
            label: const Text('Edit Grade Scale'),
          ),
      ],
    );
  }

  Widget _buildFooter(List<GradeScale> grades, bool isEditing) {
    final style =
    AppTypography.bodySmall.copyWith(color: AppColors.textSecondary);
    if (isEditing) {
      return Text(
        'Ranges are percentages (0 to 100) and must be continuous with no gaps.',
        style: style,
      );
    }
    final passMark = GradeScaleValidator.passMark(grades);
    return Text(
      passMark == null ? 'Passing Mark: not set' : 'Passing Mark: $passMark%',
      style: style,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.errors});

  final List<String> errors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final error in errors)
            Text(
              error,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No grade scale found. Add rows in Supabase, or check read access (RLS).',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(onPressed: onRetry, child: const Text('Reload')),
          ],
        ),
      ),
    );
  }
}
