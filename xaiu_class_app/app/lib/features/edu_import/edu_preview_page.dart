// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/pill_chip.dart';
import '../../data/sources/zf/zf_semester.dart';
import '../../providers/app_providers.dart';

/// 导入前的预览：先看清楚拿到什么，再决定覆盖还是追加。
class EduPreviewPage extends ConsumerStatefulWidget {
  const EduPreviewPage({
    super.key,
    required this.courses,
    required this.skipped,
    required this.term,
    required this.studentId,
  });

  final List<Course> courses;
  final int skipped;
  final ZfTerm term;
  final String studentId;

  @override
  ConsumerState<EduPreviewPage> createState() => _EduPreviewPageState();
}

class _EduPreviewPageState extends ConsumerState<EduPreviewPage> {
  bool _importing = false;

  @override
  Widget build(BuildContext context) {
    final courses = <Course>[...widget.courses]
      ..sort((a, b) {
        final byDay = a.weekday.compareTo(b.weekday);
        return byDay != 0 ? byDay : a.startPeriod.compareTo(b.startPeriod);
      });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: <Widget>[
                    Material(
                      color: context.cardColor,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: context.primaryTextColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const PillChip(text: '课表预览'),
                    const Spacer(),
                    const PillChip(
                      text: '来自教务',
                      color: Color(0xFF047857),
                      background: Color(0xFFE7F8F0),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: <Widget>[
                    Text(
                      '读取到 ' + courses.length.toString() + ' 门课程',
                      style: TextStyle(
                        fontSize: 30,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: context.primaryTextColor,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.term.xnm.toString() +
                          '-' +
                          (widget.term.xnm + 1).toString() +
                          ' 学年 · ' +
                          widget.term.xqmText +
                          ' · 学号 ' +
                          _mask(widget.studentId),
                      style: TextStyle(
                        fontSize: 12,
                        color: context.secondaryTextColor,
                      ),
                    ),
                    if (widget.skipped > 0) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                        '有 ' + widget.skipped.toString() + ' 条数据格式异常，已跳过',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppPalette.warning,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    for (final course in courses) _PreviewTile(course: course),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.info_outline,
                          size: 13,
                          color: context.faintTextColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '导入前会自动备份当前课表；覆盖导入只删除此前从教务导入的课程，手动添加的课程不受影响。',
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.5,
                              color: context.faintTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  children: <Widget>[
                    PrimaryButton(
                      label: _importing ? '正在导入…' : '覆盖导入',
                      icon: Icons.download_done,
                      loading: _importing,
                      onPressed: _importing ? null : () => _import(replace: true),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _importing ? null : () => _import(replace: false),
                      child: Text(
                        '追加导入（保留已有教务课程）',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _import({required bool replace}) async {
    setState(() => _importing = true);
    final all = await ref.read(coursesProvider.future);
    // 导入前自动备份，误覆盖可以在「我的 → 数据」里恢复
    await ref.read(eduPrefsProvider).saveBackup(all);
    final semester = ref.read(semesterProvider).valueOrNull;
    var base = all;
    if (replace && semester != null) {
      base = all
          .where((course) =>
              !(course.semesterId == semester.id &&
                  course.source == CourseSource.edu))
          .toList();
    }
    await ref.read(coursesProvider.notifier).replaceAll(
          <Course>[...base, ...widget.courses],
        );
    ref.read(homeTabProvider.notifier).state = 1;
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已导入 ' + widget.courses.length.toString() + ' 门课程')),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  String _mask(String id) {
    if (id.length <= 4) {
      return id;
    }
    return id.substring(0, 2) + '****' + id.substring(id.length - 2);
  }
}

class _PreviewTile extends StatelessWidget {
  const _PreviewTile({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor, width: 0.8),
        boxShadow: context.softShadow,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: context.courseBackground(course.colorIndex),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  weekdayShortName(course.weekday),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.courseForeground(course.colorIndex),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  course.startPeriod.toString() +
                      '-' +
                      course.endPeriod.toString(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: context.courseForeground(course.colorIndex),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  course.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  <String>[
                    if (course.room != null) course.room!,
                    if (course.teacher != null) course.teacher!,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: context.pageBottomColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              course.weeks.length.toString() + ' 周',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: context.secondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
