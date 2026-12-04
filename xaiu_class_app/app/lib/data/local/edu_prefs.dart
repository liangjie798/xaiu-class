import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaiu_core/xaiu_core.dart';

/// 教务导入相关的本地配置：教务地址、学号、导入前备份。
class EduPrefs {
  EduPrefs(this._preferences);

  final SharedPreferences _preferences;

  static const String defaultBaseUrl = 'https://jwxt.xaiu.edu.cn/';
  static const String _baseUrlKey = 'edu.base_url';
  static const String _studentIdKey = 'edu.student_id';
  static const String _backupKey = 'courses.backup';

  String get baseUrl {
    final value = _preferences.getString(_baseUrlKey);
    if (value == null || value.isEmpty) {
      return defaultBaseUrl;
    }
    return value;
  }

  Future<void> saveBaseUrl(String value) =>
      _preferences.setString(_baseUrlKey, value);

  String get studentId => _preferences.getString(_studentIdKey) ?? '';

  Future<void> saveStudentId(String value) =>
      _preferences.setString(_studentIdKey, value.trim());

  Future<void> saveBackup(List<Course> courses, {DateTime? at}) async {
    final payload = jsonEncode(<String, Object?>{
      'at': (at ?? DateTime.now()).toIso8601String(),
      'courses': courses.map((course) => course.toJson()).toList(),
    });
    await _preferences.setString(_backupKey, payload);
  }

  CourseBackup? loadBackup() {
    final raw = _preferences.getString(_backupKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final at = DateTime.tryParse((decoded['at'] ?? '').toString());
      final rawCourses = decoded['courses'];
      final courses = <Course>[];
      if (rawCourses is List) {
        for (final item in rawCourses) {
          if (item is Map) {
            courses.add(Course.fromJson(Map<String, Object?>.from(item)));
          }
        }
      }
      if (at == null || courses.isEmpty) {
        return null;
      }
      return CourseBackup(at: at, courses: courses);
    } on FormatException {
      return null;
    }
  }

  Future<void> clearBackup() => _preferences.remove(_backupKey);
}

class CourseBackup {
  const CourseBackup({required this.at, required this.courses});

  final DateTime at;
  final List<Course> courses;

  int get count => courses.length;
}
