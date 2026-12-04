import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

void main() {
  test('Course 序列化往返', () {
    final course = Course(
      id: 'c1',
      semesterId: 'sem',
      name: '大学英语',
      weekday: 3,
      startPeriod: 5,
      endPeriod: 6,
      weeks: <int>{2, 4, 6},
      teacher: '王老师',
      room: '1 教 205',
      source: CourseSource.manual,
      colorIndex: 3,
    );
    final restored = Course.fromJson(course.toJson());
    expect(restored, course);
    expect(restored.weeks, <int>{2, 4, 6});
  });

  test('Semester 序列化往返', () {
    final semester = Semester(
      id: 'sem',
      name: '第一学期',
      firstMonday: DateTime(2026, 8, 31),
      totalWeeks: 20,
    );
    final restored = Semester.fromJson(semester.toJson());
    expect(restored.firstMonday, DateTime(2026, 8, 31));
    expect(restored.totalWeeks, 20);
  });

  test('ScheduleTemplate 序列化往返', () {
    final restored = ScheduleTemplate.fromJson(ScheduleLibrary.winter.toJson());
    expect(restored.slots.length, 10);
    expect(restored.slotOf(1)?.start, '08:10');
  });

  test('周次文案压缩区间', () {
    expect(weeksLabel(<int>{1, 2, 3, 4}), '1-4 周');
    expect(weeksLabel(<int>{1, 2, 4}), '1-2、4 周');
    expect(weeksLabel(<int>{1, 3, 5}, oddOnly: true), '1、3、5 周（单周）');
  });
}
