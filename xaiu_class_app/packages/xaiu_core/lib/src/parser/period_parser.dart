/// 节次区间（含首尾）。
class PeriodRange {
  const PeriodRange({required this.start, required this.end});

  final int start;
  final int end;

  int get span => end - start + 1;

  @override
  String toString() => 'PeriodRange(' + start.toString() + '-' + end.toString() + ')';
}

/// 把「3-4节」「第5节」这类文本解析成节次区间。
abstract final class PeriodParser {
  static final RegExp _range = RegExp(r'^(\d+)\s*-\s*(\d+)$');
  static final RegExp _digits = RegExp(r'\d+');

  /// [maxPeriod] 为学校单日最大节次，超出会被截断并保持 start <= end。
  static PeriodRange parse(String? raw, {int maxPeriod = 12}) {
    final text = (raw ?? '').trim().replaceAll('第', '').replaceAll('节', '').trim();
    if (text.isEmpty) {
      return const PeriodRange(start: 1, end: 1);
    }

    final range = _range.firstMatch(text);
    if (range != null) {
      final first = int.tryParse(range.group(1) ?? '');
      final second = int.tryParse(range.group(2) ?? '');
      if (first != null && second != null) {
        final low = first <= second ? first : second;
        final high = first <= second ? second : first;
        return _clamp(low, high, maxPeriod);
      }
    }

    final digits = _digits.firstMatch(text)?.group(0);
    final single = int.tryParse(digits ?? '');
    if (single == null) {
      return const PeriodRange(start: 1, end: 1);
    }
    return _clamp(single, single, maxPeriod);
  }

  static PeriodRange _clamp(int start, int end, int maxPeriod) {
    final safeStart = start.clamp(1, maxPeriod);
    final safeEnd = end.clamp(safeStart, maxPeriod);
    return PeriodRange(start: safeStart, end: safeEnd);
  }
}
