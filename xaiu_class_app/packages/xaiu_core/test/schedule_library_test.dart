import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

void main() {
  test('10 月到次年 4 月使用冬季作息', () {
    expect(ScheduleLibrary.resolve(DateTime(2026, 12, 3)).id, 'winter');
    expect(ScheduleLibrary.resolve(DateTime(2027, 3, 1)).id, 'winter');
  });

  test('5 月到 9 月使用夏季作息', () {
    expect(ScheduleLibrary.resolve(DateTime(2026, 6, 1)).id, 'summer');
    expect(ScheduleLibrary.resolve(DateTime(2026, 9, 30)).id, 'summer');
  });

  test('边界日期', () {
    expect(ScheduleLibrary.resolve(DateTime(2026, 10, 1)).id, 'winter');
    expect(ScheduleLibrary.resolve(DateTime(2027, 5, 1)).id, 'summer');
  });

  test('用户锁定优先', () {
    expect(
      ScheduleLibrary.resolve(DateTime(2026, 6, 1), overrideId: 'winter').id,
      'winter',
    );
  });

  test('冬季作息 10 节完整，夏季标记不完整', () {
    expect(ScheduleLibrary.winter.slots.length, 10);
    expect(ScheduleLibrary.winter.hasIncompleteSlots, isFalse);
    expect(ScheduleLibrary.summer.hasIncompleteSlots, isTrue);
  });

  test('时间换算正确', () {
    final slot = ScheduleLibrary.winter.slotOf(1);
    expect(slot?.startMinutes, 8 * 60 + 10);
    expect(slot?.endMinutes, 9 * 60);
  });
}
