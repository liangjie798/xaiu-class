import 'dart:convert';

// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xaiu_class/app.dart';
import 'package:xaiu_class/features/timetable/widgets/timetable_grid.dart';
import 'package:xaiu_class/providers/app_providers.dart';
import 'package:xaiu_core/xaiu_core.dart';

const String _semesterJson =
    '{"id":"sem-test","name":"测试学期","firstMonday":"2026-08-31",'
    '"totalWeeks":20,"isActive":true}';

final String _courseJson = jsonEncode(<Map<String, Object?>>[
  <String, Object?>{
    'id': 'c1',
    'semesterId': 'sem-test',
    'name': '高等数学',
    'weekday': 1,
    'startPeriod': 3,
    'endPeriod': 4,
    'weeks': <int>[1, 2, 3, 4, 5, 6, 7, 8],
    'teacher': '李老师',
    'room': '3 号教学楼 302',
    'source': 'manual',
    'colorIndex': 0,
  },
]);

Future<Widget> _bootstrap(
  Map<String, Object> values, {
  required Widget child,
}) async {
  SharedPreferences.setMockInitialValues(values);
  final preferences = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(preferences),
      nowProvider.overrideWith(
        (ref) => Stream<DateTime>.value(DateTime(2026, 9, 1, 9, 30)),
      ),
    ],
    child: child,
  );
}

void main() {
  testWidgets('首次启动进入引导页', (tester) async {
    final widget = await _bootstrap(
      <String, Object>{},
      child: const XaiuClassApp(),
    );
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    // 强制登录：开屏后停在登录页
    expect(find.text('登录'), findsWidgets);
    expect(find.text('发送验证码'), findsOneWidget);
  });

  testWidgets('周课表把课程渲染到正确位置', (tester) async {
    final widget = await _bootstrap(
      <String, Object>{
        'settings.onboarding_done': true,
        'semester.v1': _semesterJson,
        'courses.v1': _courseJson,
      },
      child: const MaterialApp(
        home: Scaffold(
          body: TimetableGrid(
            week: 1,
            template: ScheduleLibrary.winter,
            semester: null,
          ),
        ),
      ),
    );
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    expect(find.text('高等数学'), findsOneWidget);
    expect(find.text('3 号教学楼 302'), findsOneWidget);
    expect(find.text('第 1 周'), findsNothing);
  });

  testWidgets('首页显示下一节课', (tester) async {
    final widget = await _bootstrap(
      <String, Object>{
        'settings.onboarding_done': true,
        'semester.v1': _semesterJson,
        'courses.v1': jsonEncode(<Map<String, Object?>>[
          <String, Object?>{
            'id': 'c2',
            'semesterId': 'sem-test',
            'name': '大学英语',
            'weekday': 2,
            'startPeriod': 3,
            'endPeriod': 4,
            'weeks': <int>[1, 2, 3, 4],
            'room': '1 号教学楼 205',
            'source': 'manual',
            'colorIndex': 1,
          },
        ]),
      },
      child: const XaiuClassApp(),
    );
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();
    final localButton = find.text('继续本地使用');
    if (localButton.evaluate().isNotEmpty) {
      await tester.tap(localButton);
      await tester.pumpAndSettle();
    }

    expect(find.text('今日'), findsWidgets);
    expect(find.text('大学英语'), findsWidgets);
    expect(find.text('下一节课'), findsOneWidget);
  });
}
