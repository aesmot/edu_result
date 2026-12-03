/// Represents a subject assigned to a particular class.
class Subject {
  final String id;
  final String name;
  final String? code;
  final String classId;

  /// class_subjects থেকে আসা সর্বোচ্চ নম্বর (না থাকলে null)।
  final double? mcqMax;
  final double? writtenMax;
  final double? practicalMax;

  const Subject({
    required this.id,
    required this.name,
    this.code,
    required this.classId,
    this.mcqMax,
    this.writtenMax,
    this.practicalMax,
  });

  /// Creates a Subject instance from a Supabase row.
  factory Subject.fromJson(
      Map<String, dynamic> json, {
        String? classId,
      }) {
    return Subject(
      id: json['subject_id'].toString(),
      name: json['subject_name'] as String,
      code: json['subject_code'] as String?,
      classId: classId ?? json['class_id']?.toString() ?? '',
      mcqMax: (json['mcq_max'] as num?)?.toDouble(),
      writtenMax: (json['written_max'] as num?)?.toDouble(),
      practicalMax: (json['practical_max'] as num?)?.toDouble(),
    );
  }

  /// Converts the subject into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'subject_id': id,
      'subject_name': name,
      'subject_code': code,
      'class_id': classId,
      'mcq_max': mcqMax,
      'written_max': writtenMax,
      'practical_max': practicalMax,
    };
  }
}
