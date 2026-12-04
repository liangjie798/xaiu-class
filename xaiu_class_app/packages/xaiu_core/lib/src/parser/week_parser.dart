/// 周次解析结果。
class WeekResult {
  const WeekResult({
    required this.weeks,
    this.oddOnly = false,
    this.evenOnly = false,
    this.unparsed = false,
  });

  final Set<int> weeks;
  final bool oddOnly;
  final bool evenOnly;

  /// 输入无法解析（空串或格式不认识），调用方需要决定兜底策略。
  final bool unparsed;

  bool get isEmpty => weeks.isEmpty;

  WeekResult withFallback(Set<int> fallback) {
    if (!unparsed && weeks.isNotEmpty) {
      return this;
    }
    return WeekResult(
      weeks: fallback,
      oddOnly: oddOnly,
      evenOnly: evenOnly,
    );
  }
}

/// 把教务系统的周次文本解析成教学周集合。
///
/// 支持：1-16周、1-15周(单)、2-16周(双)、1-8周,10-16周、1,3,5周、第1-4周。
abstract final class WeekParser {
  static final RegExp _range = RegExp(r'^(\d+)\s*-\s*(\d+)$');
  static final RegExp _brackets = RegExp(r'[（(][^）)]*[）)]');
  static final RegExp _splitters = RegExp(r'[，,、;；\s]+');
  static final RegExp _nonDigits = RegExp(r'[^0-9]+');

  static WeekResult parse(String? raw) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) {
      return const WeekResult(weeks: <int>{}, unparsed: true);
    }

    var oddOnly = text.contains('单');
    var evenOnly = text.contains('双');
    if (oddOnly && evenOnly) {
      oddOnly = false;
      evenOnly = false;
    }

    final cleaned = text
        .replaceAll(_brackets, '')
        .replaceAll('第', '')
        .replaceAll('周', '')
        .trim();

    final weeks = <int>{};
    var matchedSomething = false;
    for (final segment in cleaned.split(_splitters)) {
      final part = segment.trim();
      if (part.isEmpty) {
        continue;
      }
      final range = _range.firstMatch(part);
      if (range != null) {
        final start = int.tryParse(range.group(1) ?? '');
        final end = int.tryParse(range.group(2) ?? '');
        if (start == null || end == null) {
          continue;
        }
        final low = start <= end ? start : end;
        final high = start <= end ? end : start;
        for (var week = low; week <= high; week++) {
          if (week > 0 && week <= 60) {
            weeks.add(week);
            matchedSomething = true;
          }
        }
        continue;
      }
      for (final single in part.split(_nonDigits)) {
        final value = int.tryParse(single);
        if (value != null && value > 0 && value <= 60) {
          weeks.add(value);
          matchedSomething = true;
        }
      }
    }

    if (!matchedSomething) {
      return const WeekResult(weeks: <int>{}, unparsed: true);
    }

    if (oddOnly) {
      weeks.removeWhere((week) => week.isEven);
    }
    if (evenOnly) {
      weeks.removeWhere((week) => week.isOdd);
    }

    return WeekResult(
      weeks: weeks,
      oddOnly: oddOnly,
      evenOnly: evenOnly,
    );
  }
}
