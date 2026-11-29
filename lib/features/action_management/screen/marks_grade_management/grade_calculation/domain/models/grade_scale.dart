
class GradeScale {
  final String id;
  final String grade;
  final int minMarks;
  final int maxMarks;
  final double gradePoint;

  const GradeScale({
    required this.id,
    required this.grade,
    required this.minMarks,
    required this.maxMarks,
    required this.gradePoint,
  });

  factory GradeScale.fromJson(Map<String, dynamic> json) {
    return GradeScale(
      id: json['id'].toString(),
      grade: json['grade'] as String,
      minMarks: (json['min_marks'] as num).toInt(),
      maxMarks: (json['max_marks'] as num).toInt(),
      gradePoint: (json['grade_point'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'grade': grade,
      'min_marks': minMarks,
      'max_marks': maxMarks,
      'grade_point': gradePoint,
    };
  }

  GradeScale copyWith({
    String? id,
    String? grade,
    int? minMarks,
    int? maxMarks,
    double? gradePoint,
  }) {
    return GradeScale(
      id: id ?? this.id,
      grade: grade ?? this.grade,
      minMarks: minMarks ?? this.minMarks,
      maxMarks: maxMarks ?? this.maxMarks,
      gradePoint: gradePoint ?? this.gradePoint,
    );
  }
}
