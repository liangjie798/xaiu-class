import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaiu_core/xaiu_core.dart';

/// 学期配置的本地存储。
class PrefsSemesterRepository implements SemesterRepository {
  PrefsSemesterRepository(this._preferences);

  final SharedPreferences _preferences;

  static const String storageKey = 'semester.v1';

  @override
  Future<Semester?> load() async {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return Semester.fromJson(Map<String, Object?>.from(decoded));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(Semester semester) async {
    await _preferences.setString(storageKey, jsonEncode(semester.toJson()));
  }

  @override
  Future<void> clear() async {
    await _preferences.remove(storageKey);
  }
}
