import 'package:flutter_test/flutter_test.dart';
import 'package:xaiu_class/data/sources/zf/zf_parser.dart';

const String _html = '''
<html><body>
<form id="loginForm">
  <input type="hidden" id="csrftoken" name="csrftoken" value="a1b2c3d4e5"/>
  <input name="yhm"/>
</form>
</body></html>
''';

Map<String, dynamic> _fixture() => <String, dynamic>{
      'kbList': <Map<String, dynamic>>[
        <String, dynamic>{
          'kcmc': '高等数学A(1)',
          'xm': '李老师',
          'cdmc': '3号教学楼302',
          'xqj': '1',
          'jcs': '3-4',
          'zcd': '1-16周',
          'jxbmc': '高数-01',
          'xf': '5.0',
        },
        <String, dynamic>{
          'kcmc': '大学英语(1)',
          'xm': '王老师',
          'cdmc': '1号教学楼205',
          'xqj': '3',
          'jcs': '1-2',
          'zcd': '2-16周(双)',
        },
        <String, dynamic>{'kcmc': '', 'xqj': '1', 'jcs': '1-2', 'zcd': '1周'},
        <String, dynamic>{
          'kcmc': '星期错误的课',
          'xqj': '9',
          'jcs': '1-2',
          'zcd': '1周',
        },
      ],
    };

void main() {
  test('从登录页取出 csrftoken', () {
    expect(extractCsrfToken(_html), 'a1b2c3d4e5');
    expect(extractCsrfToken('<html></html>'), isNull);
  });

  test('识别登录页返回体', () {
    expect(looksLikeLoginPage('<form id="login_slogin"></form>'), isTrue);
    expect(looksLikeLoginPage('{"kbList":[]}'), isFalse);
  });

  test('解析课表并统计异常条目', () {
    final result = parseTimetable(_fixture(), semesterId: 'sem-test');
    expect(result.courses.length, 2);
    expect(result.skipped, 2);

    final math = result.courses.first;
    expect(math.name, '高等数学A(1)');
    expect(math.teacher, '李老师');
    expect(math.room, '3号教学楼302');
    expect(math.weekday, 1);
    expect(math.startPeriod, 3);
    expect(math.endPeriod, 4);
    expect(math.weeks.length, 16);
    expect(math.credit, 5.0);
    expect(math.semesterId, 'sem-test');

    final english = result.courses.last;
    expect(english.weekday, 3);
    expect(english.evenOnly, isTrue);
    expect(english.weeks, <int>{2, 4, 6, 8, 10, 12, 14, 16});
  });

  test('周次缺失时回落到全学期', () {
    final json = <String, dynamic>{
      'kbList': <Map<String, dynamic>>[
        <String, dynamic>{'kcmc': '体育', 'xqj': '4', 'jcs': '7-8', 'zcd': ''},
      ],
    };
    final result = parseTimetable(json, semesterId: 'sem', fallbackWeeks: 18);
    expect(result.courses.single.weeks.length, 18);
  });

  test('tryDecodeJson 只接受 JSON', () {
    expect(tryDecodeJson('{"a":1}'), isNotNull);
    expect(tryDecodeJson('<html></html>'), isNull);
    expect(tryDecodeJson(''), isNull);
  });
}
