import '../model/course.dart';
import '../model/next_class.dart';
import '../model/schedule.dart';
import '../model/semester.dart';
import '../model/term_phase.dart';

/// 只保留年月日，避免时分秒污染周次计算。
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// 学期时钟：周次、阶段、今日课程、下一节课都在这里推导。
///
/// 所有方法都是纯函数式的，不读系统时间，调用方必须显式传入 now，
/// 这样单元测试可以随意控制「现在」。
class SemesterClock {
  SemesterClock(this.semester);

  final Semester semester;

  DateTime get firstDay => dateOnly(semester.firstMonday);

  /// 当前是第几教学周。开学前返回 0 或负数，表示尚未进入学期。
  int weekOf(DateTime now) {
    final diff = dateOnly(now).difference(firstDay).inDays;
    return (diff / 7).floor() + 1;
  }

  TermPhase phaseOf(DateTime now) {
    final week = weekOf(now);
    if (week < 1) {
      return TermPhase.beforeTerm;
    }
    if (week > semester.totalWeeks) {
      return TermPhase.afterTerm;
    }
    return TermPhase.inTerm;
  }

  /// 把任意周次夹到合法区间，供界面翻页使用。
  int clampWeek(int week) => week.clamp(1, semester.totalWeeks);

  /// 距离开学还有多少天（开学后为 0）。
  int daysUntilStart(DateTime now) {
    final diff = firstDay.difference(dateOnly(now)).inDays;
    return diff > 0 ? diff : 0;
  }

  DateTime dateOf(int week, int weekday) => semester.dateOf(week, weekday);

  /// 某一天、某一周要上的课，按开始节次排序。
  List<Course> coursesOn(List<Course> all, DateTime day, int week) {
    final weekday = day.weekday;
    final list = all
        .where((course) => course.weekday == weekday && course.activeInWeek(week))
        .toList()
      ..sort((a, b) => a.startPeriod.compareTo(b.startPeriod));
    return list;
  }

  /// 下一节课：今天还没开始的最近一节。今天没有课时返回 null。
  NextClass? nextClassOn(
    List<Course> all,
    DateTime now,
    ScheduleTemplate template,
  ) {
    final phase = phaseOf(now);
    if (phase != TermPhase.inTerm) {
      return null;
    }
    final week = weekOf(now);
    final today = coursesOn(all, now, week);
    for (final course in today) {
      final start = template.startTimeOf(course.startPeriod, now);
      if (start == null) {
        continue;
      }
      if (start.isAfter(now)) {
        return NextClass(
          course: course,
          startAt: start,
          endAt: template.endTimeOf(course.endPeriod, now),
        );
      }
    }
    return null;
  }

  /// 正在上的课（同一时间可能有多门，取最早开始的）。
  Course? ongoingCourse(
    List<Course> all,
    DateTime now,
    ScheduleTemplate template,
  ) {
    if (phaseOf(now) != TermPhase.inTerm) {
      return null;
    }
    final week = weekOf(now);
    final today = coursesOn(all, now, week);
    for (final course in today) {
      final start = template.startTimeOf(course.startPeriod, now);
      final end = template.endTimeOf(course.endPeriod, now);
      if (start == null || end == null) {
        continue;
      }
      if (!now.isBefore(start) && now.isBefore(end)) {
        return course;
      }
    }
    return null;
  }
}
