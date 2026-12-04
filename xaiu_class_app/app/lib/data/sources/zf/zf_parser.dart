import 'dart:convert';

import 'package:xaiu_core/xaiu_core.dart';

/// 一次课表解析的结果。
class TimetableParseResult {
  const TimetableParseResult({required this.courses, this.skipped = 0});

  final List<Course> courses;
  final int skipped;
}

/// 从登录页 HTML 里取出 csrftoken。
String? extractCsrfToken(String html) {
  final patterns = <RegExp>[
    RegExp(r'name="csrftoken"[^>]*value="([^"]+)"'),
    RegExp(r'value="([^"]+)"[^>]*name="csrftoken"'),
    RegExp(r'id="csrftoken"[^>]*value="([^"]+)"'),
  ];
  for (final pattern in patterns) {
    final match = pattern.firstMatch(html);
    if (match != null) {
      return match.group(1);
    }
  }
  return null;
}

/// 判断返回体是不是登录页（会话失效的典型表现）。
bool looksLikeLoginPage(String body) =>
    body.contains('login_slogin') ||
    body.contains('用户登录') ||
    body.contains('yhm');

/// 解析正方课表 JSON（kbList）。
TimetableParseResult parseTimetable(
  Map<String, dynamic> json, {
  required String semesterId,
  int colorOffset = 0,
  int fallbackWeeks = 20,
}) {
  final raw = json['kbList'];
  if (raw is! List) {
    return const TimetableParseResult(courses: <Course>[]);
  }
  final courses = <Course>[];
  var skipped = 0;
  for (final item in raw) {
    if (item is! Map) {
      skipped++;
      continue;
    }
    final map = Map<String, dynamic>.from(item);
    final name = (map['kcmc'] ?? '').toString().trim();
    final weekday = int.tryParse((map['xqj'] ?? '').toString());
    if (name.isEmpty || weekday == null || weekday < 1 || weekday > 7) {
      skipped++;
      continue;
    }
    final period = PeriodParser.parse((map['jcs'] ?? '').toString());
    final weekResult = WeekParser.parse((map['zcd'] ?? '').toString());
    final weeks = weekResult.weeks.isEmpty
        ? <int>{for (var week = 1; week <= fallbackWeeks; week++) week}
        : weekResult.weeks;
    courses.add(
      Course(
        id: semesterId + '-edu-' + courses.length.toString() + '-' + weekday.toString(),
        semesterId: semesterId,
        name: name,
        teacher: _text(map['xm']) ?? _text(map['jsxm']),
        room: _text(map['cdmc']),
        campus: _text(map['xqmc']),
        weekday: weekday,
        startPeriod: period.start,
        endPeriod: period.end,
        weeks: weeks,
        classNo: _text(map['jxbmc']),
        credit: double.tryParse((map['xf'] ?? '').toString()),
        oddOnly: weekResult.oddOnly,
        evenOnly: weekResult.evenOnly,
        source: CourseSource.edu,
        colorIndex: (colorOffset + courses.length) % 8,
        updatedAt: DateTime.now(),
      ),
    );
  }
  return TimetableParseResult(courses: courses, skipped: skipped);
}

/// 解析 JSON 字符串，失败返回 null。
Map<String, dynamic>? tryDecodeJson(String body) {
  final text = body.trim();
  if (!text.startsWith('{') && !text.startsWith('[')) {
    return null;
  }
  try {
    final decoded = jsonDecode(text);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
  } on FormatException {
    return null;
  }
  return null;
}

String? _text(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text == 'null') {
    return null;
  }
  return text;
}
