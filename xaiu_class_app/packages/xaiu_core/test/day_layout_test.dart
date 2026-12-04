import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

Course course({
  required String id,
  required int start,
  required int end,
  int weekday = 1,
  String name = '课程',
}) {
  return Course(
    id: id,
    semesterId: 'sem',
    name: name,
    weekday: weekday,
    startPeriod: start,
    endPeriod: end,
    weeks: <int>{1, 2, 3},
  );
}

void main() {
  test('无冲突时每个块占满宽度', () {
    final blocks = layoutDay(<Course>[
      course(id: 'a', start: 1, end: 2),
      course(id: 'b', start: 3, end: 4),
    ]);
    expect(blocks.length, 2);
    for (final block in blocks) {
      expect(block.colCount, 1);
      expect(block.colIndex, 0);
    }
  });

  test('两门课冲突时各占一半', () {
    final blocks = layoutDay(<Course>[
      course(id: 'a', start: 3, end: 4),
      course(id: 'b', start: 4, end: 5),
    ]);
    expect(blocks.length, 2);
    final counts = blocks.map((block) => block.colCount).toSet();
    expect(counts, <int>{2});
    final indexes = blocks.map((block) => block.colIndex).toSet();
    expect(indexes, <int>{0, 1});
    expect(blocks.first.widthFactor, 0.5);
  });

  test('三门课冲突时各占三分之一', () {
    final blocks = layoutDay(<Course>[
      course(id: 'a', start: 1, end: 4),
      course(id: 'b', start: 2, end: 4),
      course(id: 'c', start: 3, end: 4),
    ]);
    expect(blocks.length, 3);
    for (final block in blocks) {
      expect(block.colCount, 3);
    }
  });

  test('空输入返回空结果', () {
    expect(layoutDay(<Course>[]), isEmpty);
  });

  test('相邻但不重叠的课不共用列', () {
    final blocks = layoutDay(<Course>[
      course(id: 'a', start: 1, end: 2),
      course(id: 'b', start: 3, end: 4),
      course(id: 'c', start: 3, end: 4),
    ]);
    final a = blocks.firstWhere((block) => block.course.id == 'a');
    expect(a.colCount, 1);
    final overlapping = blocks.where((block) => block.course.id != 'a');
    for (final block in overlapping) {
      expect(block.colCount, 2);
    }
  });
}
