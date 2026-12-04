/// 学期配置：所有周次计算的基准。
class Semester {
  const Semester({
    required this.id,
    required this.name,
    required this.firstMonday,
    this.totalWeeks = 20,
    this.xnm,
    this.xqm,
    this.isActive = true,
  });

  final String id;
  final String name;

  /// 第 1 教学周的周一（只取年月日）。
  final DateTime firstMonday;

  final int totalWeeks;

  /// 教务的学年参数，例如 2026。
  final String? xnm;

  /// 教务的学期参数：3 秋季、12 春季、16 短学期。
  final String? xqm;

  final bool isActive;

  DateTime get startDate =>
      DateTime(firstMonday.year, firstMonday.month, firstMonday.day);

  /// 第 [week] 周、星期 [weekday] 对应的自然日。
  DateTime dateOf(int week, int weekday) {
    final offsetDays = (week - 1) * 7 + (weekday - 1);
    return startDate.add(Duration(days: offsetDays));
  }

  Semester copyWith({
    String? id,
    String? name,
    DateTime? firstMonday,
    int? totalWeeks,
    String? xnm,
    String? xqm,
    bool? isActive,
  }) {
    return Semester(
      id: id ?? this.id,
      name: name ?? this.name,
      firstMonday: firstMonday ?? this.firstMonday,
      totalWeeks: totalWeeks ?? this.totalWeeks,
      xnm: xnm ?? this.xnm,
      xqm: xqm ?? this.xqm,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'firstMonday': _formatDate(firstMonday),
        'totalWeeks': totalWeeks,
        'xnm': xnm,
        'xqm': xqm,
        'isActive': isActive,
      };

  static Semester fromJson(Map<String, Object?> json) {
    final rawDate = json['firstMonday']?.toString() ?? '';
    final parsed = DateTime.tryParse(rawDate) ?? DateTime(DateTime.now().year, 9, 1);
    return Semester(
      id: (json['id'] ?? 'semester').toString(),
      name: (json['name'] ?? '当前学期').toString(),
      firstMonday: DateTime(parsed.year, parsed.month, parsed.day),
      totalWeeks: _asInt(json['totalWeeks'], 20),
      xnm: json['xnm']?.toString(),
      xqm: json['xqm']?.toString(),
      isActive: json['isActive'] != false,
    );
  }

  @override
  String toString() => 'Semester(' + name + ')';
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return date.year.toString() + '-' + month + '-' + day;
}

int _asInt(Object? value, int fallback) {
  if (value is int) {
    return value;
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
