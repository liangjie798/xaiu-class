/// 日期与时间的展示格式。
const List<String> weekdayNames = <String>[
  '周一',
  '周二',
  '周三',
  '周四',
  '周五',
  '周六',
  '周日',
];

const List<String> weekdayShort = <String>['一', '二', '三', '四', '五', '六', '日'];
const List<String> weekdayEn = <String>[
  'MON',
  'TUE',
  'WED',
  'THU',
  'FRI',
  'SAT',
  'SUN',
];

String weekdayName(int weekday) {
  if (weekday < 1 || weekday > 7) {
    return '未知';
  }
  return weekdayNames[weekday - 1];
}

String weekdayShortName(int weekday) {
  if (weekday < 1 || weekday > 7) {
    return '?';
  }
  return weekdayShort[weekday - 1];
}

String monthDayText(DateTime date) =>
    date.month.toString() + ' 月 ' + date.day.toString() + ' 日';

String clockText(DateTime? time) {
  if (time == null) {
    return '--:--';
  }
  return twoDigits(time.hour) + ':' + twoDigits(time.minute);
}

String twoDigits(int value) => value < 10 ? '0' + value.toString() : value.toString();

/// 12.07 这种短日期。
String shortDate(DateTime date) =>
    twoDigits(date.month) + '.' + twoDigits(date.day);

String dateOnlyIso(DateTime date) {
  final month = twoDigits(date.month);
  final day = twoDigits(date.day);
  return date.year.toString() + '-' + month + '-' + day;
}

/// 取本周周一（只保留年月日）。
DateTime mondayOfWeek(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: day.weekday - 1));
}
