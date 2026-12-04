// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/widgets/app_background.dart';
import '../../providers/app_providers.dart';
import 'widgets/timetable_grid.dart';
import 'widgets/week_switcher.dart';

String _shortSemester(String? name) {
  if (name == null || name.isEmpty) {
    return '未设置学期';
  }
  final match = RegExp(r'(\d{4})-(\d{4}).*?第([一二三])学期').firstMatch(name);
  if (match == null) {
    return name.length > 14 ? name.substring(0, 14) : name;
  }
  final index = <String>['一', '二', '三'].indexOf(match.group(3)!) + 1;
  return match.group(1)! + '-' + match.group(2)! + ' · 第' + index.toString() + '学期';
}

class TimetablePage extends ConsumerWidget {
  const TimetablePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semester = ref.watch(semesterProvider).valueOrNull;
    final clock = ref.watch(semesterClockProvider);
    final template = ref.watch(scheduleTemplateProvider);
    final week = ref.watch(selectedWeekProvider);
    final totalWeeks = semester?.totalWeeks ?? 20;
    final currentWeek = clock?.clampWeek(clock.weekOf(DateTime.now())) ?? 1;
    final start = semester?.dateOf(week, 1);
    final end = semester?.dateOf(week, 7);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppPalette.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.calendar_month,
                        size: 15,
                        color: Colors.white,
                      ),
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
                        _shortSemester(semester?.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '课表',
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
                            '一眼看清这一周，左右切换教学周',
                            style: TextStyle(
                              fontSize: 13,
                              color: context.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.wb_sunny_outlined,
                            size: 14,
                            color: AppPalette.warning,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            template.name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: context.primaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: WeekCard(
                  week: week,
                  totalWeeks: totalWeeks,
                  isCurrentWeek: week == currentWeek,
                  startDate: start,
                  endDate: end,
                  onChanged: (value) {
                    ref.read(selectedWeekProvider.notifier).state =
                        value.clamp(1, totalWeeks);
                  },
                ),
              ),
              if (template.hasIncompleteSlots)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline,
                        size: 13,
                        color: AppPalette.warning,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '夏季作息部分节次时间待学校公布',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.secondaryTextColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.06, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: SizedBox.expand(
                      key: ValueKey<int>(week),
                      child: TimetableGrid(
                        week: week,
                        template: template,
                        semester: semester,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppPalette.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '课表只存在本机',
                      style: TextStyle(
                        fontSize: 10,
                        color: context.faintTextColor,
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
}
