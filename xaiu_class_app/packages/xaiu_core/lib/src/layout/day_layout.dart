import '../model/course.dart';
import '../model/course_block.dart';

/// 把某一天的课程排成互不遮挡的块。
///
/// 算法：先按开始节次排序，把时间上相连的课程归为一簇；簇内用「区间图着色」的
/// 贪心策略分配列，最后把列序号和总列数写回每个块。这样两门课冲突时各占一半宽度，
/// 三门冲突时各占三分之一，而不是相互覆盖。
List<CourseBlock> layoutDay(List<Course> courses) {
  if (courses.isEmpty) {
    return const <CourseBlock>[];
  }

  final sorted = List<Course>.of(courses)
    ..sort((a, b) {
      final byStart = a.startPeriod.compareTo(b.startPeriod);
      if (byStart != 0) {
        return byStart;
      }
      return a.endPeriod.compareTo(b.endPeriod);
    });

  final result = <CourseBlock>[];
  var cluster = <Course>[];
  var clusterEnd = -1;

  void flush() {
    if (cluster.isEmpty) {
      return;
    }
    final columns = <List<Course>>[];
    for (final course in cluster) {
      var placed = false;
      for (final column in columns) {
        if (column.last.endPeriod < course.startPeriod) {
          column.add(course);
          placed = true;
          break;
        }
      }
      if (!placed) {
        columns.add(<Course>[course]);
      }
    }
    for (var index = 0; index < columns.length; index++) {
      for (final course in columns[index]) {
        result.add(CourseBlock(
          course: course,
          colIndex: index,
          colCount: columns.length,
        ));
      }
    }
    cluster = <Course>[];
    clusterEnd = -1;
  }

  for (final course in sorted) {
    if (cluster.isNotEmpty && course.startPeriod > clusterEnd) {
      flush();
    }
    cluster.add(course);
    if (course.endPeriod > clusterEnd) {
      clusterEnd = course.endPeriod;
    }
  }
  flush();

  return result;
}
