import 'package:test/test.dart';
import 'package:xaiu_core/xaiu_core.dart';

Course course({String id = 'a', String room = '302'}) => Course(
      id: id,
      semesterId: 'sem',
      name: '高等数学',
      weekday: 1,
      startPeriod: 3,
      endPeriod: 4,
      weeks: <int>{1, 2, 3},
      room: room,
    );

void main() {
  test('顺序无关', () {
    final a = fingerprintOf(<Course>[course(id: 'a'), course(id: 'b', room: '303')]);
    final b = fingerprintOf(<Course>[course(id: 'b', room: '303'), course(id: 'a')]);
    expect(a, b);
  });

  test('教室变化导致指纹变化', () {
    final a = fingerprintOf(<Course>[course()]);
    final b = fingerprintOf(<Course>[course(room: '305')]);
    expect(a, isNot(b));
  });

  test('指纹长度固定', () {
    expect(fingerprintOf(<Course>[]).length, 8);
  });
}
