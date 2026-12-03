/// একটা ক্লাস-গ্রুপের নম্বরের নিয়ম: কোন ঘর দেখাবে আর ডিফল্ট কত।
class MarkRule {
  final int fromClass;
  final int toClass;
  final bool showMcq;
  final bool showWritten;
  final bool showPractical;

  /// ডিফল্ট সর্বোচ্চ নম্বর (শুধু দৃশ্যমান ঘরের জন্য)।
  final double defaultMcq;
  final double defaultWritten;
  final double defaultPractical;

  const MarkRule({
    required this.fromClass,
    required this.toClass,
    this.showMcq = true,
    this.showWritten = true,
    this.showPractical = true,
    this.defaultMcq = 0,
    this.defaultWritten = 100,
    this.defaultPractical = 0,
  });

  bool covers(int classNumber) =>
      classNumber >= fromClass && classNumber <= toClass;
}

class MarkRules {
  MarkRules._();

  /// ★ নিয়ম বদলাতে বা নতুন ক্লাস (যেমন ১১, ১২) যোগ করতে শুধু এই তালিকা বদলান।
  static const List<MarkRule> _rules = [
    // Class 1-5: শুধু Written
    MarkRule(
      fromClass: 1,
      toClass: 5,
      showMcq: false,
      showPractical: false,
    ),
    // Class 6-8: MCQ + Written
    MarkRule(
      fromClass: 6,
      toClass: 8,
      showPractical: false,
    ),
    // Class 9-10: MCQ + Written + Practical
    MarkRule(
      fromClass: 9,
      toClass: 10,
    ),
    // উদাহরণ (পরে চালু করুন):
    // MarkRule(fromClass: 11, toClass: 12),
  ];

  /// কোনো নিয়ম না মিললে (বা ক্লাস নম্বর না পেলে) সব ঘর দেখাবে।
  static const MarkRule _fallback = MarkRule(fromClass: 0, toClass: 999);

  /// ক্লাসের নাম থেকে প্রথম সংখ্যা বের করে ("Class 9 (Dakhil)" → 9)।
  static int? classNumberFromName(String className) {
    final match = RegExp(r'\d+').firstMatch(className);
    return match == null ? null : int.tryParse(match.group(0)!);
  }

  /// ক্লাসের নাম দিয়ে নিয়ম খোঁজে।
  static MarkRule forClassName(String className) {
    final number = classNumberFromName(className);
    if (number == null) return _fallback;
    for (final rule in _rules) {
      if (rule.covers(number)) return rule;
    }
    return _fallback;
  }
}
