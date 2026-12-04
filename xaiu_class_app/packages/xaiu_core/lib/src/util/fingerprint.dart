import '../model/course.dart';

/// 给一组课程算一个稳定的指纹，用来判断「课表有没有变」。
///
/// 使用 FNV-1a 32 位散列，不引入 crypto 依赖；指纹只用于比较，不用于安全场景。
String fingerprintOf(Iterable<Course> courses) {
  final parts = <String>[];
  for (final course in courses) {
    final weeks = (course.weeks.toList()..sort()).join('.');
    parts.add(<String>[
      course.name,
      course.teacher ?? '',
      course.room ?? '',
      course.weekday.toString(),
      course.startPeriod.toString(),
      course.endPeriod.toString(),
      weeks,
    ].join('~'));
  }
  parts.sort();

  var hash = 0x811c9dc5;
  for (final unit in parts.join('\n').codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
