import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaiu_core/xaiu_core.dart';

/// 用 SharedPreferences 存整个课程列表（v0.1 数据量很小，够用；后续换 Drift）。
class PrefsCourseRepository implements CourseRepository {
  PrefsCourseRepository(this._preferences);

  final SharedPreferences _preferences;

  static const String storageKey = 'courses.v1';

  @override
  Future<List<Course>> loadAll() async {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return const <Course>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <Course>[];
      }
      final result = <Course>[];
      for (final item in decoded) {
        if (item is Map) {
          result.add(Course.fromJson(Map<String, Object?>.from(item)));
        }
      }
      return result;
    } on FormatException {
      return const <Course>[];
    }
  }

  @override
  Future<void> saveAll(List<Course> courses) async {
    final payload = jsonEncode(
      courses.map((course) => course.toJson()).toList(),
    );
    await _preferences.setString(storageKey, payload);
  }
}
