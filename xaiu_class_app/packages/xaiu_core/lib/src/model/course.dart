import 'course_source.dart';

/// 一门课程在一次排课中的投影。
///
/// 注意：这里描述的是「课表上的一格」，不是培养方案里的课程本体。
/// 同一门课如果单双周分开排，就会产生两条 [Course]。
class Course {
  const Course({
    required this.id,
    required this.semesterId,
    required this.name,
    required this.weekday,
    required this.startPeriod,
    required this.endPeriod,
    required this.weeks,
    this.teacher,
    this.room,
    this.campus,
    this.classNo,
    this.credit,
    this.oddOnly = false,
    this.evenOnly = false,
    this.source = CourseSource.manual,
    this.colorIndex = 0,
    this.note,
    this.updatedAt,
  });

  final String id;
  final String semesterId;
  final String name;

  /// 1 表示周一，7 表示周日，与 [DateTime.weekday] 一致。
  final int weekday;

  /// 起始节次（从 1 开始）。
  final int startPeriod;

  /// 结束节次（含）。
  final int endPeriod;

  /// 该课程实际出现的教学周集合。
  final Set<int> weeks;

  final String? teacher;
  final String? room;
  final String? campus;
  final String? classNo;
  final double? credit;

  /// 是否仅在单周上课（仅用于展示，判定仍以 [weeks] 为准）。
  final bool oddOnly;

  /// 是否仅在双周上课（仅用于展示，判定仍以 [weeks] 为准）。
  final bool evenOnly;

  final CourseSource source;
  final int colorIndex;
  final String? note;
  final DateTime? updatedAt;

  int get periodSpan => endPeriod - startPeriod + 1;

  bool activeInWeek(int week) => weeks.contains(week);

  String get periodLabel => startPeriod == endPeriod
      ? '第' + startPeriod.toString() + '节'
      : '第' + startPeriod.toString() + '-' + endPeriod.toString() + '节';

  Course copyWith({
    String? id,
    String? semesterId,
    String? name,
    int? weekday,
    int? startPeriod,
    int? endPeriod,
    Set<int>? weeks,
    String? teacher,
    String? room,
    String? campus,
    String? classNo,
    double? credit,
    bool? oddOnly,
    bool? evenOnly,
    CourseSource? source,
    int? colorIndex,
    String? note,
    DateTime? updatedAt,
  }) {
    return Course(
      id: id ?? this.id,
      semesterId: semesterId ?? this.semesterId,
      name: name ?? this.name,
      weekday: weekday ?? this.weekday,
      startPeriod: startPeriod ?? this.startPeriod,
      endPeriod: endPeriod ?? this.endPeriod,
      weeks: weeks ?? this.weeks,
      teacher: teacher ?? this.teacher,
      room: room ?? this.room,
      campus: campus ?? this.campus,
      classNo: classNo ?? this.classNo,
      credit: credit ?? this.credit,
      oddOnly: oddOnly ?? this.oddOnly,
      evenOnly: evenOnly ?? this.evenOnly,
      source: source ?? this.source,
      colorIndex: colorIndex ?? this.colorIndex,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() {
    final sortedWeeks = weeks.toList()..sort();
    return <String, Object?>{
      'id': id,
      'semesterId': semesterId,
      'name': name,
      'weekday': weekday,
      'startPeriod': startPeriod,
      'endPeriod': endPeriod,
      'weeks': sortedWeeks,
      'teacher': teacher,
      'room': room,
      'campus': campus,
      'classNo': classNo,
      'credit': credit,
      'oddOnly': oddOnly,
      'evenOnly': evenOnly,
      'source': source.name,
      'colorIndex': colorIndex,
      'note': note,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static Course fromJson(Map<String, Object?> json) {
    final rawWeeks = json['weeks'];
    final weeks = <int>{};
    if (rawWeeks is List) {
      for (final item in rawWeeks) {
        final value = item is int ? item : int.tryParse(item.toString());
        if (value != null) {
          weeks.add(value);
        }
      }
    }
    return Course(
      id: (json['id'] ?? '').toString(),
      semesterId: (json['semesterId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      weekday: _asInt(json['weekday'], 1),
      startPeriod: _asInt(json['startPeriod'], 1),
      endPeriod: _asInt(json['endPeriod'], 1),
      weeks: weeks,
      teacher: _asText(json['teacher']),
      room: _asText(json['room']),
      campus: _asText(json['campus']),
      classNo: _asText(json['classNo']),
      credit: _asDouble(json['credit']),
      oddOnly: json['oddOnly'] == true,
      evenOnly: json['evenOnly'] == true,
      source: CourseSource.parse(_asText(json['source'])),
      colorIndex: _asInt(json['colorIndex'], 0),
      note: _asText(json['note']),
      updatedAt: _asDate(json['updatedAt']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Course &&
        other.id == id &&
        other.semesterId == semesterId &&
        other.name == name &&
        other.weekday == weekday &&
        other.startPeriod == startPeriod &&
        other.endPeriod == endPeriod &&
        other.weeks.length == weeks.length &&
        other.weeks.containsAll(weeks) &&
        other.teacher == teacher &&
        other.room == room &&
        other.classNo == classNo &&
        other.credit == credit &&
        other.source == source &&
        other.colorIndex == colorIndex;
  }

  @override
  int get hashCode => Object.hash(
        id,
        semesterId,
        name,
        weekday,
        startPeriod,
        endPeriod,
        Object.hashAll(weeks.toList()..sort()),
        teacher,
        room,
        colorIndex,
      );

  @override
  String toString() {
    return 'Course(' + name + ', 周' + weekday.toString() + ', ' + periodLabel + ')';
  }
}

int _asInt(Object? value, int fallback) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double? _asDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '');
}

String? _asText(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text == 'null') {
    return null;
  }
  return text;
}

DateTime? _asDate(Object? value) {
  final text = _asText(value);
  if (text == null) {
    return null;
  }
  return DateTime.tryParse(text);
}
