import 'course.dart';

/// 课表网格里的一个渲染单元：课程 + 重叠布局信息。
class CourseBlock {
  const CourseBlock({
    required this.course,
    this.colIndex = 0,
    this.colCount = 1,
  });

  final Course course;

  /// 同一时段重叠时的列序号（从 0 开始）。
  final int colIndex;

  /// 同一时段重叠时的总列数。
  final int colCount;

  int get startPeriod => course.startPeriod;
  int get endPeriod => course.endPeriod;
  int get span => course.periodSpan;

  /// 单块宽度占比（0 到 1）。
  double get widthFactor => 1 / colCount;

  /// 单块左侧偏移占比（0 到 1）。
  double get leftFactor => colIndex / colCount;

  CourseBlock copyWith({int? colIndex, int? colCount}) => CourseBlock(
        course: course,
        colIndex: colIndex ?? this.colIndex,
        colCount: colCount ?? this.colCount,
      );
}
