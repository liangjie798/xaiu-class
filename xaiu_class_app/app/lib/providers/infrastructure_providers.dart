import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../data/local/edu_prefs.dart';
import '../data/local/prefs_course_repository.dart';
import '../data/local/prefs_semester_repository.dart';

/// 由 main 在启动时覆盖；未覆盖直接抛错，避免悄悄用空实例。
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider 必须在 main() 中覆盖');
});

final Provider<CourseRepository> courseRepositoryProvider =
    Provider<CourseRepository>((ref) {
  return PrefsCourseRepository(ref.watch(sharedPreferencesProvider));
});

final Provider<EduPrefs> eduPrefsProvider = Provider<EduPrefs>((ref) {
  return EduPrefs(ref.watch(sharedPreferencesProvider));
});

final Provider<SemesterRepository> semesterRepositoryProvider =
    Provider<SemesterRepository>((ref) {
  return PrefsSemesterRepository(ref.watch(sharedPreferencesProvider));
});

/// 每 30 秒推进一次的「现在」，供倒计时与大字号时间展示使用。
final StreamProvider<DateTime> nowProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  while (true) {
    await Future<void>.delayed(const Duration(seconds: 30));
    yield DateTime.now();
  }
});
