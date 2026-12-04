// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_card.dart';
import '../../providers/app_providers.dart';
import '../edu_import/edu_import_page.dart';
import '../manual_add/manual_add_page.dart';
import 'widgets/course_tile.dart';
import 'widgets/next_class_card.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semester = ref.watch(semesterProvider).valueOrNull;
    final clock = ref.watch(semesterClockProvider);
    final template = ref.watch(scheduleTemplateProvider);
    final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
    final courses = ref.watch(todayCoursesProvider);
    final next = ref.watch(nextClassProvider);
    final phase = clock?.phaseOf(now) ?? TermPhase.beforeTerm;
    final week = clock?.clampWeek(clock.weekOf(now)) ?? 1;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              _TopBar(
                trailing: phase == TermPhase.inTerm
                    ? '第 ' + week.toString() + ' 周 · ' + template.name
                    : (semester?.name ?? '未设置学期'),
              ),
              const SizedBox(height: 18),
              _TitleRow(
                now: now,
                count: courses.length,
                onAdd: () => _showAddSheet(context, ref),
              ),
              const SizedBox(height: 20),
              if (phase == TermPhase.inTerm) ...<Widget>[
                const NextClassHero(),
                const SizedBox(height: 24),
                _SectionBar(
                  count: courses.length,
                  onViewWeek: () =>
                      ref.read(homeTabProvider.notifier).state = 1,
                ),
                const SizedBox(height: 14),
                if (courses.isEmpty)
                  const _EmptyToday()
                else
                  ..._buildTimeline(context, courses, template, now, next),
                const SizedBox(height: 8),
                _Footer(now: now, template: template, courses: courses),
              ] else
                _HolidayCard(phase: phase, clock: clock, now: now),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTimeline(
    BuildContext context,
    List<Course> courses,
    ScheduleTemplate template,
    DateTime now,
    NextClass? next,
  ) {
    final widgets = <Widget>[];
    for (var index = 0; index < courses.length; index++) {
      final course = courses[index];
      final end = template.endTimeOf(course.endPeriod, now);
      widgets.add(
        CourseTimelineTile(
          course: course,
          template: template,
          date: now,
          isLast: index == courses.length - 1,
          isNext: next?.course.id == course.id,
          isPast: end != null && end.isBefore(now),
        ),
      );
    }
    return widgets;
  }

  Future<void> _showAddSheet(BuildContext context, WidgetRef ref) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.cardColor,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '添加课程',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.primaryTextColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '可以从教务系统拉取，也可以自己填。',
                style: TextStyle(fontSize: 12, color: context.secondaryTextColor),
              ),
              const SizedBox(height: 16),
              _WayTile(
                icon: Icons.cloud_download_outlined,
                title: '教务导入',
                subtitle: '内置网页登录教务，点「识别导课」自动读取本学期课表',
                highlight: true,
                onTap: () => Navigator.pop(sheetContext, 'edu'),
              ),
              const SizedBox(height: 10),
              _WayTile(
                icon: Icons.edit_note,
                title: '手动录入',
                subtitle: '临时课、补课、教务里没有的安排',
                onTap: () => Navigator.pop(sheetContext, 'manual'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }
    if (action == 'manual') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ManualAddPage()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const EduImportPage()),
      );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.trailing});

  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: AppPalette.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.calendar_month, size: 15, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(
          '西外课表',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: context.primaryTextColor,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            trailing,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 11, color: context.secondaryTextColor),
          ),
        ),
      ],
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.now, required this.count, required this.onAdd});

  final DateTime now;
  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final countText = count == 0 ? '今天没有课' : '今天有 ' + count.toString() + ' 节课';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '今天',
                style: TextStyle(
                  fontSize: 40,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  color: context.primaryTextColor,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                monthDayText(now) + ' ' + weekdayName(now.weekday) + ' · ' + countText,
                style: TextStyle(fontSize: 13, color: context.secondaryTextColor),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: context.cardColor,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onAdd,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.borderColor),
                boxShadow: context.softShadow,
              ),
              child: const Icon(Icons.add, color: AppPalette.primary, size: 24),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionBar extends StatelessWidget {
  const _SectionBar({required this.count, required this.onViewWeek});

  final int count;
  final VoidCallback onViewWeek;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          '今日课程',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: context.primaryTextColor,
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(
            count.toString() + ' 节',
            style: TextStyle(fontSize: 12, color: context.faintTextColor),
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onViewWeek,
          child: const Row(
            children: <Widget>[
              Text(
                '查看周课表',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.primary,
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.arrow_forward, size: 14, color: AppPalette.primary),
            ],
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.now, required this.template, required this.courses});

  final DateTime now;
  final ScheduleTemplate template;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return const SizedBox(height: 8);
    }
    final last = courses.last;
    final end = template.endTimeOf(last.endPeriod, now) ??
        template.endTimeOf(10, now);
    final text = end == null
        ? '今天最后一节课时间待更新'
        : '今天最后一节课 ' + clockText(end) + ' 结束';
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: <Widget>[
          Expanded(child: Container(height: 1, color: context.borderColor)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text,
              style: TextStyle(fontSize: 11, color: context.faintTextColor),
            ),
          ),
          Expanded(child: Container(height: 1, color: context.borderColor)),
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: <Widget>[
          Icon(Icons.wb_sunny_outlined, size: 36, color: context.faintTextColor),
          const SizedBox(height: 12),
          Text(
            '今天没有课',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: context.primaryTextColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '可以去图书馆，或者点右上角补一门课',
            style: TextStyle(fontSize: 12, color: context.secondaryTextColor),
          ),
        ],
      ),
    );
  }
}

class _HolidayCard extends StatelessWidget {
  const _HolidayCard({
    required this.phase,
    required this.clock,
    required this.now,
  });

  final TermPhase phase;
  final SemesterClock? clock;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final before = phase == TermPhase.beforeTerm;
    final days = clock?.daysUntilStart(now) ?? 0;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      child: Column(
        children: <Widget>[
          Icon(
            before ? Icons.flight_takeoff : Icons.beach_access_outlined,
            size: 40,
            color: AppPalette.primary,
          ),
          const SizedBox(height: 14),
          Text(
            before ? '还没开学' : '学期已结束',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.primaryTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            before ? '距离开学还有 ' + days.toString() + ' 天' : '到「我的」里更新学期设置即可继续',
            style: TextStyle(fontSize: 13, color: context.secondaryTextColor),
          ),
        ],
      ),
    );
  }
}

class _WayTile extends StatelessWidget {
  const _WayTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlight ? const Color(0xFFF2F7FF) : context.cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlight ? const Color(0xFFCFE0FF) : context.borderColor,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: highlight ? AppPalette.primary : context.primaryTintColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: highlight ? Colors.white : AppPalette.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: context.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.faintTextColor),
            ],
          ),
        ),
      ),
    );
  }
}
