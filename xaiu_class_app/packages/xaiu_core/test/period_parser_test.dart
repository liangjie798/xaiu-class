import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

void main() {
  test('解析区间', () {
    final range = PeriodParser.parse('3-4节');
    expect(range.start, 3);
    expect(range.end, 4);
    expect(range.span, 2);
  });

  test('解析单节', () {
    final range = PeriodParser.parse('第5节');
    expect(range.start, 5);
    expect(range.end, 5);
  });

  test('倒序输入自动纠正', () {
    final range = PeriodParser.parse('4-2');
    expect(range.start, 2);
    expect(range.end, 4);
  });

  test('超出最大节次时截断', () {
    final range = PeriodParser.parse('1-13');
    expect(range.start, 1);
    expect(range.end, 12);
  });

  test('空输入回落到第 1 节', () {
    final range = PeriodParser.parse('');
    expect(range.start, 1);
    expect(range.end, 1);
  });
}
