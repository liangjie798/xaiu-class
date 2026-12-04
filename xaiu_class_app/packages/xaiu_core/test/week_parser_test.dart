import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

void main() {
  group('WeekParser 常规', () {
    test('解析连续区间', () {
      final result = WeekParser.parse('1-16周');
      expect(result.weeks.length, 16);
      expect(result.weeks.contains(1), isTrue);
      expect(result.weeks.contains(16), isTrue);
      expect(result.oddOnly, isFalse);
      expect(result.evenOnly, isFalse);
      expect(result.unparsed, isFalse);
    });

    test('解析单周', () {
      final result = WeekParser.parse('1-15周(单)');
      expect(result.weeks, <int>{1, 3, 5, 7, 9, 11, 13, 15});
      expect(result.oddOnly, isTrue);
    });

    test('解析双周', () {
      final result = WeekParser.parse('2-16周(双)');
      expect(result.weeks.length, 8);
      expect(result.weeks.contains(2), isTrue);
      expect(result.weeks.contains(16), isTrue);
      expect(result.weeks.contains(3), isFalse);
      expect(result.evenOnly, isTrue);
    });

    test('解析跳周', () {
      final result = WeekParser.parse('1-8周,10-16周');
      expect(result.weeks.contains(8), isTrue);
      expect(result.weeks.contains(9), isFalse);
      expect(result.weeks.contains(10), isTrue);
      expect(result.weeks.length, 15);
    });

    test('解析枚举', () {
      final result = WeekParser.parse('1,3,5,7周');
      expect(result.weeks, <int>{1, 3, 5, 7});
    });

    test('带「第」字', () {
      final result = WeekParser.parse('第1-4周');
      expect(result.weeks, <int>{1, 2, 3, 4});
    });

    test('单双周同时出现时不做过滤', () {
      final result = WeekParser.parse('1-16周(单双周)');
      expect(result.weeks.length, 16);
      expect(result.oddOnly, isFalse);
      expect(result.evenOnly, isFalse);
    });
  });

  group('WeekParser 异常输入', () {
    test('空串标记为未解析', () {
      final result = WeekParser.parse('');
      expect(result.unparsed, isTrue);
      expect(result.weeks.isEmpty, isTrue);
    });

    test('null 标记为未解析', () {
      final result = WeekParser.parse(null);
      expect(result.unparsed, isTrue);
    });

    test('无法识别的文本', () {
      final result = WeekParser.parse('周次待定');
      expect(result.unparsed, isTrue);
    });

    test('withFallback 使用兜底周次', () {
      final result = WeekParser.parse('').withFallback(<int>{1, 2, 3});
      expect(result.weeks, <int>{1, 2, 3});
      expect(result.unparsed, isFalse);
    });

    test('已有结果时 withFallback 不覆盖', () {
      final result = WeekParser.parse('1-2周').withFallback(<int>{9});
      expect(result.weeks, <int>{1, 2});
    });
  });
}
