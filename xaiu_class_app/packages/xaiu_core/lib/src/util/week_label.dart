import '../model/course.dart';

/// 把教学周集合压缩成「1-8、10-16 周」这种人类可读文本。
String weeksLabel(Set<int> weeks, {bool oddOnly = false, bool evenOnly = false}) {
  if (weeks.isEmpty) {
    return '周次未设置';
  }
  final sorted = weeks.toList()..sort();
  final parts = <String>[];
  var rangeStart = sorted.first;
  var previous = sorted.first;

  for (var index = 1; index < sorted.length; index++) {
    final current = sorted[index];
    if (current == previous + 1) {
      previous = current;
      continue;
    }
    parts.add(_formatRange(rangeStart, previous));
    rangeStart = current;
    previous = current;
  }
  parts.add(_formatRange(rangeStart, previous));

  var label = parts.join('、') + ' 周';
  if (oddOnly) {
    label = label + '（单周）';
  } else if (evenOnly) {
    label = label + '（双周）';
  }
  return label;
}

/// 课程卡片上更紧凑的周次文本。
String courseWeeksLabel(Course course) =>
    weeksLabel(course.weeks, oddOnly: course.oddOnly, evenOnly: course.evenOnly);

String _formatRange(int start, int end) {
  if (start == end) {
    return start.toString();
  }
  return start.toString() + '-' + end.toString();
}
