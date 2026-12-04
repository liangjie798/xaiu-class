import 'course.dart';

/// 「下一节课」的推导结果。
class NextClass {
  const NextClass({
    required this.course,
    required this.startAt,
    required this.endAt,
  });

  final Course course;
  final DateTime startAt;
  final DateTime? endAt;

  /// 距离上课还有多少分钟（调用时计算）。
  int minutesLeft(DateTime now) {
    final diff = startAt.difference(now).inMinutes;
    return diff < 0 ? 0 : diff;
  }

  /// 是否已经在上课。
  bool isOngoing(DateTime now) {
    final end = endAt;
    if (end == null) {
      return false;
    }
    return !now.isBefore(startAt) && now.isBefore(end);
  }
}
