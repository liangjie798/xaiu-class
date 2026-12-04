import 'schedule.dart';

/// 内置作息表与切换规则。
///
/// 数据来源：学校 2023/2024 版冬季作息公告与校方会议纪要。夏季表仅确认到第 4 节，
/// 缺失部分保持 null，界面必须显式提示「时间待更新」，不能猜。
abstract final class ScheduleLibrary {
  static const PeriodSlot _w1 = PeriodSlot(index: 1, start: '08:10', end: '09:00');
  static const PeriodSlot _w2 = PeriodSlot(index: 2, start: '09:05', end: '09:55');
  static const PeriodSlot _w3 = PeriodSlot(index: 3, start: '10:15', end: '11:05');
  static const PeriodSlot _w4 = PeriodSlot(index: 4, start: '11:10', end: '12:00');
  static const PeriodSlot _w5 = PeriodSlot(index: 5, start: '13:50', end: '14:40');
  static const PeriodSlot _w6 = PeriodSlot(index: 6, start: '14:45', end: '15:35');
  static const PeriodSlot _w7 = PeriodSlot(index: 7, start: '15:55', end: '16:45');
  static const PeriodSlot _w8 = PeriodSlot(index: 8, start: '16:50', end: '17:40');
  static const PeriodSlot _w9 = PeriodSlot(index: 9, start: '18:30', end: '19:20');
  static const PeriodSlot _w10 = PeriodSlot(index: 10, start: '19:25', end: '20:15');

  /// 冬季作息：10 月 1 日至次年 4 月 30 日。
  static const ScheduleTemplate winter = ScheduleTemplate(
    id: 'winter',
    name: '冬季作息',
    monthDayFrom: '10-01',
    monthDayTo: '04-30',
    builtin: true,
    slots: <PeriodSlot>[_w1, _w2, _w3, _w4, _w5, _w6, _w7, _w8, _w9, _w10],
  );

  /// 夏季作息：5 月 1 日至 9 月 30 日。第 5 节之后待学校公布。
  static const ScheduleTemplate summer = ScheduleTemplate(
    id: 'summer',
    name: '夏季作息',
    monthDayFrom: '05-01',
    monthDayTo: '09-30',
    builtin: true,
    note: '第 5 节及以后的时间待学校公布，可手动补充',
    slots: <PeriodSlot>[
      _w1,
      _w2,
      _w3,
      _w4,
      PeriodSlot(index: 5),
      PeriodSlot(index: 6),
      PeriodSlot(index: 7),
      PeriodSlot(index: 8),
      PeriodSlot(index: 9),
      PeriodSlot(index: 10),
    ],
  );

  static const List<ScheduleTemplate> all = <ScheduleTemplate>[winter, summer];

  /// 按日期决定使用哪套作息；[overrideId] 为用户手动锁定。
  static ScheduleTemplate resolve(DateTime now, {String? overrideId}) {
    if (overrideId != null) {
      for (final template in all) {
        if (template.id == overrideId) {
          return template;
        }
      }
    }
    final today = monthDay(now);
    for (final template in all) {
      final from = template.monthDayFrom;
      final to = template.monthDayTo;
      if (from == null || to == null) {
        continue;
      }
      if (_inRange(today, from, to)) {
        return template;
      }
    }
    return winter;
  }

  /// MM-dd 字符串，用于跨年区间比较。
  static String monthDay(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return month + '-' + day;
  }

  static bool _inRange(String value, String from, String to) {
    if (from.compareTo(to) <= 0) {
      return value.compareTo(from) >= 0 && value.compareTo(to) <= 0;
    }
    return value.compareTo(from) >= 0 || value.compareTo(to) <= 0;
  }
}
