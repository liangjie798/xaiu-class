import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import 'course_providers.dart';
import 'infrastructure_providers.dart';
import 'semester_providers.dart';
import 'settings_providers.dart';

/// 主框架底部 Tab：0 今日、1 课表、2 我的。
final StateProvider<int> homeTabProvider = StateProvider<int>((ref) => 0);

/// 当前生效的作息表（自动冬夏切换，或用户锁定）。
final Provider<ScheduleTemplate> scheduleTemplateProvider =
    Provider<ScheduleTemplate>((ref) {
  final mode = ref.watch(settingsProvider).templateMode;
  final String? overrideId = switch (mode) {
    AppTemplateMode.auto => null,
    AppTemplateMode.winter => 'winter',
    AppTemplateMode.summer => 'summer',
  };
  return ScheduleLibrary.resolve(DateTime.now(), overrideId: overrideId);
});

/// 课表页当前正在看的教学周。
final StateProvider<int> selectedWeekProvider = StateProvider<int>((ref) {
  final clock = ref.watch(semesterClockProvider);
  if (clock == null) {
    return 1;
  }
  return clock.clampWeek(clock.weekOf(DateTime.now()));
});

/// 某一周、每一天的课程块（已完成重叠布局）。
final weekBlocksProvider = Provider.family<Map<int, List<CourseBlock>>, int>((ref, week) {
  final courses = ref
      .watch(activeCoursesProvider)
      .where((course) => course.activeInWeek(week))
      .toList();
  final result = <int, List<CourseBlock>>{};
  for (var weekday = 1; weekday <= 7; weekday++) {
    result[weekday] = layoutDay(
      courses.where((course) => course.weekday == weekday).toList(),
    );
  }
  return result;
});

final Provider<List<Course>> todayCoursesProvider = Provider<List<Course>>((ref) {
  final clock = ref.watch(semesterClockProvider);
  if (clock == null) {
    return const <Course>[];
  }
  final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
  if (clock.phaseOf(now) != TermPhase.inTerm) {
    return const <Course>[];
  }
  return clock.coursesOn(
    ref.watch(activeCoursesProvider),
    now,
    clock.weekOf(now),
  );
});

final Provider<NextClass?> nextClassProvider = Provider<NextClass?>((ref) {
  final clock = ref.watch(semesterClockProvider);
  if (clock == null) {
    return null;
  }
  final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
  return clock.nextClassOn(
    ref.watch(activeCoursesProvider),
    now,
    ref.watch(scheduleTemplateProvider),
  );
});

final Provider<Course?> ongoingCourseProvider = Provider<Course?>((ref) {
  final clock = ref.watch(semesterClockProvider);
  if (clock == null) {
    return null;
  }
  final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
  return clock.ongoingCourse(
    ref.watch(activeCoursesProvider),
    now,
    ref.watch(scheduleTemplateProvider),
  );
});
