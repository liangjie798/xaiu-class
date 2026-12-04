import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:xaiu_core/xaiu_core.dart';

import 'zf_parser.dart';

/// 正方课表页 HTML 的兜底解析。
///
/// 只在「网页内 fetch JSON」失败时启用：按表格行列定位星期与节次，
/// 再从每个单元格的文本里猜出课程名、教师、周次、教室。
TimetableParseResult parseTimetableHtml(
  String html, {
  required String semesterId,
  int colorOffset = 0,
  int fallbackWeeks = 20,
}) {
  final document = html_parser.parse(html);
  final table = document.querySelector('#kbtable') ??
      document.querySelector('table.kbtable') ??
      _findTableWithWeekdays(document);
  if (table == null) {
    return const TimetableParseResult(courses: <Course>[]);
  }

  final rows = table.querySelectorAll('tr');
  final courses = <Course>[];
  var skipped = 0;

  for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
    final cells = rows[rowIndex].querySelectorAll('td');
    if (cells.length < 8) {
      continue;
    }
    for (var weekday = 1; weekday <= 7; weekday++) {
      final cellIndex = weekday;
      if (cellIndex >= cells.length) {
        break;
      }
      final cell = cells[cellIndex];
      final blocks = cell.querySelectorAll('.kbcontent');
      final nodes = blocks.isEmpty ? <Element>[cell] : blocks;
      for (final node in nodes) {
        final text = _extractText(node);
        if (text.isEmpty) {
          continue;
        }
        final parsed = _parseBlock(text, fallbackWeeks);
        if (parsed == null) {
          skipped++;
          continue;
        }
        final period = _periodForRow(rowIndex, parsed.periodLabel);
        courses.add(
          Course(
            id: semesterId + '-html-' + courses.length.toString(),
            semesterId: semesterId,
            name: parsed.name,
            teacher: parsed.teacher,
            room: parsed.room,
            weekday: weekday,
            startPeriod: period.$1,
            endPeriod: period.$2,
            weeks: parsed.weeks,
            oddOnly: parsed.oddOnly,
            evenOnly: parsed.evenOnly,
            source: CourseSource.edu,
            colorIndex: (colorOffset + courses.length) % 8,
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
  }
  return TimetableParseResult(courses: courses, skipped: skipped);
}

Element? _findTableWithWeekdays(Document document) {
  final tables = document.querySelectorAll('table');
  for (final table in tables) {
    final text = table.text;
    if (text.contains('星期一') && text.contains('星期二')) {
      return table;
    }
  }
  return null;
}

String _extractText(Element node) {
  final raw = node.text.replaceAll('\u00a0', ' ');
  final lines = raw
      .split(RegExp(r'[\r\n]+'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty && !RegExp(r'^-+$').hasMatch(line))
      .toList();
  return lines.join('\n');
}

class _ParsedBlock {
  const _ParsedBlock({
    required this.name,
    required this.weeks,
    this.teacher,
    this.room,
    this.periodLabel,
    this.oddOnly = false,
    this.evenOnly = false,
  });

  final String name;
  final Set<int> weeks;
  final String? teacher;
  final String? room;
  final String? periodLabel;
  final bool oddOnly;
  final bool evenOnly;
}

_ParsedBlock? _parseBlock(String text, int fallbackWeeks) {
  final lines = text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  if (lines.isEmpty) {
    return null;
  }
  final name = lines.first;
  if (name.isEmpty) {
    return null;
  }

  var weeks = <int>{};
  String? room;
  String? teacher;
  String? periodLabel;
  var oddOnly = false;
  var evenOnly = false;

  for (final line in lines.skip(1)) {
    final weekResult = WeekParser.parse(line);
    if (!weekResult.unparsed && weekResult.weeks.isNotEmpty) {
      weeks = weekResult.weeks;
      oddOnly = weekResult.oddOnly;
      evenOnly = weekResult.evenOnly;
      continue;
    }
    if (_looksLikeRoom(line)) {
      room ??= line;
      continue;
    }
    if (RegExp(r'^\d+(-\d+)?节?$').hasMatch(line)) {
      periodLabel ??= line;
      continue;
    }
    teacher ??= line;
  }

  if (weeks.isEmpty) {
    weeks = <int>{for (var week = 1; week <= fallbackWeeks; week++) week};
  }
  return _ParsedBlock(
    name: name,
    weeks: weeks,
    teacher: teacher,
    room: room,
    periodLabel: periodLabel,
    oddOnly: oddOnly,
    evenOnly: evenOnly,
  );
}

bool _looksLikeRoom(String line) {
  return RegExp(r'(楼|教室|实验|机房|场|室|号|栋)').hasMatch(line) ||
      RegExp(r'^[A-Za-z]?\d{1,3}-\d{2,4}$').hasMatch(line);
}

(int, int) _periodForRow(int rowIndex, String? periodLabel) {
  if (periodLabel != null) {
    final range = PeriodParser.parse(periodLabel);
    return (range.start, range.end);
  }
  final start = rowIndex < 1 ? 1 : rowIndex;
  return (start, start);
}
