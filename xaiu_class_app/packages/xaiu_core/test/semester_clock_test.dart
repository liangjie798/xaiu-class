import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

final semester = Semester(
  id: 'sem-2026-1',
  name: '2026-2027 学年第一学期',
  firstMonday: DateTime(2026, 8, 31),
  totalWeeks: 20,
);

Course mondayCourse(int start, int end) => Course(
      id: 'c' + start.toString(),
      semesterId: semester.id,
      name: '高等数学',
      weekday: 1,
      startPeriod: start,
      endPeriod: end,
      weeks: <int>{1, 2, 3, 4, 5},
    );

void main() {
  final clock = SemesterClock(semester);

  test('开学第一周是第 1 周', () {
    expect(clock.weekOf(DateTime(2026, 8, 31)), 1);
    expect(clock.weekOf(DateTime(2026, 9, 6)), 1);
  });

  test('第三周计算正确', () {
    expect(clock.weekOf(DateTime(2026, 9, 14)), 3);
  });

  test('开学前处于 beforeTerm', () {
    expect(clock.phaseOf(DateTime(2026, 8, 20)), TermPhase.beforeTerm);
    expect(clock.daysUntilStart(DateTime(2026, 8, 20)), 11);
  });

  test('正常教学周处于 inTerm', () {
    expect(clock.phaseOf(DateTime(2026, 9, 14)), TermPhase.inTerm);
  });

  test('超出总周数处于 afterTerm', () {
    expect(clock.phaseOf(DateTime(2027, 2, 1)), TermPhase.afterTerm);
  });

  test('clampWeek 限制在合法范围', () {
    expect(clock.clampWeek(0), 1);
    expect(clock.clampWeek(99), 20);
  });

  test('dateOf 换算到正确日期', () {
    final date = clock.dateOf(3, 1);
    expect(date, DateTime(2026, 9, 14));
  });

  test('下一节课取当天最近的未开始课程', () {
    final courses = <Course>[mondayCourse(1, 2), mondayCourse(3, 4)];
    final next = clock.nextClassOn(
      courses,
      DateTime(2026, 8, 31, 8, 30),
      ScheduleLibrary.winter,
    );
    expect(next, isNotNull);
    expect(next!.course.startPeriod, 3);
    expect(next.startAt, DateTime(2026, 8, 31, 10, 15));
  });

  test('今天没有剩余课程时返回 null', () {
    final courses = <Course>[mondayCourse(1, 2)];
    final next = clock.nextClassOn(
      courses,
      DateTime(2026, 8, 31, 12, 0),
      ScheduleLibrary.winter,
    );
    expect(next, isNull);
  });

  test('正在上课时能识别 ongoing', () {
    final courses = <Course>[mondayCourse(1, 2)];
    final ongoing = clock.ongoingCourse(
      courses,
      DateTime(2026, 8, 31, 8, 30),
      ScheduleLibrary.winter,
    );
    expect(ongoing, isNotNull);
    expect(ongoing!.startPeriod, 1);
  });

  test('寒假期间不产生下一节课', () {
    final next = clock.nextClassOn(
      <Course>[mondayCourse(1, 2)],
      DateTime(2027, 2, 1, 8, 0),
      ScheduleLibrary.winter,
    );
    expect(next, isNull);
  });
}
