/// 单个节次的时间。
class PeriodSlot {
  const PeriodSlot({required this.index, this.start, this.end});

  /// 节次编号，从 1 开始。
  final int index;

  /// 开始时间，格式 HH:mm，未知时为 null。
  final String? start;

  /// 结束时间，格式 HH:mm，未知时为 null。
  final String? end;

  int? get startMinutes => parseClock(start);
  int? get endMinutes => parseClock(end);

  bool get isComplete => startMinutes != null && endMinutes != null;

  Map<String, Object?> toJson() => <String, Object?>{
        'index': index,
        'start': start,
        'end': end,
      };

  static PeriodSlot fromJson(Map<String, Object?> json) {
    return PeriodSlot(
      index: int.tryParse(json['index']?.toString() ?? '') ?? 0,
      start: _text(json['start']),
      end: _text(json['end']),
    );
  }
}

/// 一套作息时间表（冬季 / 夏季 / 用户自定义）。
class ScheduleTemplate {
  const ScheduleTemplate({
    required this.id,
    required this.name,
    required this.slots,
    this.monthDayFrom,
    this.monthDayTo,
    this.builtin = false,
    this.note,
  });

  final String id;
  final String name;
  final List<PeriodSlot> slots;

  /// 生效起止日期，格式 MM-dd，例如 10-01 至 04-30。
  final String? monthDayFrom;
  final String? monthDayTo;

  final bool builtin;
  final String? note;

  int get periodCount => slots.length;

  PeriodSlot? slotOf(int index) {
    for (final slot in slots) {
      if (slot.index == index) {
        return slot;
      }
    }
    return null;
  }

  /// 节次在某天的开始时间；时间未知时返回 null。
  DateTime? startTimeOf(int index, DateTime day) {
    final minutes = slotOf(index)?.startMinutes;
    if (minutes == null) {
      return null;
    }
    return DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
  }

  /// 节次在某天的结束时间；时间未知时返回 null。
  DateTime? endTimeOf(int index, DateTime day) {
    final minutes = slotOf(index)?.endMinutes;
    if (minutes == null) {
      return null;
    }
    return DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
  }

  /// 是否存在缺失的时间段（例如夏季表第 5 节以后待公布）。
  bool get hasIncompleteSlots => slots.any((slot) => !slot.isComplete);

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'slots': slots.map((slot) => slot.toJson()).toList(),
        'monthDayFrom': monthDayFrom,
        'monthDayTo': monthDayTo,
        'builtin': builtin,
        'note': note,
      };

  static ScheduleTemplate fromJson(Map<String, Object?> json) {
    final rawSlots = json['slots'];
    final slots = <PeriodSlot>[];
    if (rawSlots is List) {
      for (final item in rawSlots) {
        if (item is Map) {
          slots.add(PeriodSlot.fromJson(item.cast<String, Object?>()));
        }
      }
    }
    slots.sort((a, b) => a.index.compareTo(b.index));
    return ScheduleTemplate(
      id: (json['id'] ?? 'custom').toString(),
      name: (json['name'] ?? '自定义作息').toString(),
      slots: slots,
      monthDayFrom: _text(json['monthDayFrom']),
      monthDayTo: _text(json['monthDayTo']),
      builtin: json['builtin'] == true,
      note: _text(json['note']),
    );
  }
}

/// 把 HH:mm 解析成「当天第几分钟」。
int? parseClock(String? text) {
  if (text == null) {
    return null;
  }
  final parts = text.trim().split(':');
  if (parts.length != 2) {
    return null;
  }
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) {
    return null;
  }
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
    return null;
  }
  return hour * 60 + minute;
}

String? _text(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text == 'null') {
    return null;
  }
  return text;
}
