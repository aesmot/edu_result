import 'package:material_ui/material_ui.dart';

class SubjectEditCardWidget extends StatelessWidget {
  final String subjectName;

  /// ঘরের শুরুর মান (Edit চাপার সময়কার)
  final String mcq;
  final String written;
  final String practical;

  final double total;
  final bool isSaving;
  final String? error;

  final ValueChanged<String> onMcqChanged;
  final ValueChanged<String> onWrittenChanged;
  final ValueChanged<String> onPracticalChanged;
  final VoidCallback onSavePressed;
  final VoidCallback onCancelPressed;

  const SubjectEditCardWidget({
    super.key,
    required this.subjectName,
    required this.mcq,
    required this.written,
    required this.practical,
    required this.total,
    required this.onMcqChanged,
    required this.onWrittenChanged,
    required this.onPracticalChanged,
    required this.onSavePressed,
    required this.onCancelPressed,
    this.isSaving = false,
    this.error,
  });

  String _fmtTotal(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Widget _field({
    required String label,
    required String initialValue,
    required ValueChanged<String> onChanged,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 55,
          height: 35,
          child: TextFormField(
            initialValue: initialValue,
            enabled: !isSaving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF007AFF)),
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Subject Name & Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF38B6FF), Color(0xFF007AFF)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        minimumSize: const Size(0, 32),
                      ),
                      onPressed: isSaving ? null : onSavePressed,
                      icon: isSaving
                          ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.save, size: 14),
                      label: const Text(
                        'Save',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(0, 32),
                    ),
                    onPressed: isSaving ? null : onCancelPressed,
                    icon: const Icon(Icons.close, size: 14),
                    label: const Text(
                      'Cancel',
                      style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Inputs: MCQ, Written, Practical & Total
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _field(
                  label: 'Mcq',
                  initialValue: mcq,
                  onChanged: onMcqChanged,
                ),
                const SizedBox(width: 16),
                _field(
                  label: 'Written',
                  initialValue: written,
                  onChanged: onWrittenChanged,
                ),
                const SizedBox(width: 16),
                _field(
                  label: 'Practical',
                  initialValue: practical,
                  onChanged: onPracticalChanged,
                ),
                const SizedBox(width: 16),
                Text(
                  'Total  ${_fmtTotal(total)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}
