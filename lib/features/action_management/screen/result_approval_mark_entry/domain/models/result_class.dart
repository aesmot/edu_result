
/// Represents a class available for result management.
class ResultClass {
  final int classId;
  final String className;

  const ResultClass({
    required this.classId,
    required this.className,
  });

  factory ResultClass.fromJson(Map<String, dynamic> json) {
    return ResultClass(
      classId: (json['class_id'] as num).toInt(),
      className: json['class_name'] as String,
    );
  }
}
