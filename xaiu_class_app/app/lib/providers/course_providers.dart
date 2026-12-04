import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import 'infrastructure_providers.dart';
import 'semester_providers.dart';

class CoursesNotifier extends AsyncNotifier<List<Course>> {
  @override
  Future<List<Course>> build() {
    return ref.watch(courseRepositoryProvider).loadAll();
  }

  Future<void> add(Course course) async {
    final current = state.valueOrNull ?? const <Course>[];
    await _persist(<Course>[...current, course]);
  }

  Future<void> addAll(List<Course> courses) async {
    if (courses.isEmpty) {
      return;
    }
    final current = state.valueOrNull ?? const <Course>[];
    await _persist(<Course>[...current, ...courses]);
  }

  Future<void> remove(String courseId) async {
    final current = state.valueOrNull ?? const <Course>[];
    await _persist(current.where((course) => course.id != courseId).toList());
  }

  Future<void> removeBySource(CourseSource source) async {
    final current = state.valueOrNull ?? const <Course>[];
    await _persist(current.where((course) => course.source != source).toList());
  }

  Future<void> replaceAll(List<Course> courses) async {
    await _persist(courses);
  }

  Future<void> clear() async {
    await _persist(const <Course>[]);
  }

  Future<void> _persist(List<Course> next) async {
    await ref.read(courseRepositoryProvider).saveAll(next);
    state = AsyncData<List<Course>>(next);
  }
}

final AsyncNotifierProvider<CoursesNotifier, List<Course>> coursesProvider =
    AsyncNotifierProvider<CoursesNotifier, List<Course>>(CoursesNotifier.new);

/// 当前学期的课程。
final Provider<List<Course>> activeCoursesProvider = Provider<List<Course>>((ref) {
  final semester = ref.watch(semesterProvider).valueOrNull;
  final all = ref.watch(coursesProvider).valueOrNull ?? const <Course>[];
  if (semester == null) {
    return const <Course>[];
  }
  return all.where((course) => course.semesterId == semester.id).toList();
});
