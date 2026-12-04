// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_text.dart';
import '../../../providers/app_providers.dart';

/// 首页顶部的「下一节课」主卡片。
class NextClassHero extends ConsumerWidget {
  const NextClassHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextClassProvider);
    final ongoing = ref.watch(ongoingCourseProvider);
    final template = ref.watch(scheduleTemplateProvider);
    final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();

    if (ongoing != null) {
      final end = template.endTimeOf(ongoing.endPeriod, now);
      return _Hero(
        label: '正在上课',
        trailing: '进行中',
        title: ongoing.name,
        room: ongoing.room,
        teacher: ongoing.teacher,
        timeText: end == null
            ? '--:--'
            : _startOf(ongoing, template, now) + ' — ' + clockText(end),
        periodText: ongoing.periodLabel,
      );
    }

    if (next == null) {
      return const _Hero(
        label: '下一节课',
        trailing: '今天已结课',
        title: '今天没有更多课程',
        room: null,
        teacher: null,
        timeText: '好好休息',
        periodText: null,
      );
    }

    final minutes = next.minutesLeft(now);
    final endText = next.endAt == null ? '' : ' — ' + clockText(next.endAt!);
    return _Hero(
      label: '下一节课',
      trailing: minutes <= 0 ? '即将开始' : minutes.toString() + ' 分钟后',
      title: next.course.name,
      room: next.course.room,
      teacher: next.course.teacher,
      timeText: clockText(next.startAt) + endText,
      periodText: next.course.periodLabel,
    );
  }

  String _startOf(Course course, ScheduleTemplate template, DateTime day) {
    final start = template.startTimeOf(course.startPeriod, day);
    return clockText(start);
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.label,
    required this.trailing,
    required this.title,
    required this.room,
    required this.teacher,
    required this.timeText,
    required this.periodText,
  });

  final String label;
  final String trailing;
  final String title;
  final String? room;
  final String? teacher;
  final String timeText;
  final String? periodText;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF3B82F6), Color(0xFF1D4ED8)],
        ),
        boxShadow: AppPalette.heroShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: <Widget>[
            const Positioned(
              right: -50,
              top: -60,
              child: _Glow(size: 200, color: Color(0x1FFFFFFF)),
            ),
            const Positioned(
              right: 40,
              bottom: -70,
              child: _Glow(size: 150, color: Color(0x14FFFFFF)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF86EFAC),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xCCFFFFFF),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x1FFFFFFF),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color(0x33FFFFFF)),
                        ),
                        child: Text(
                          trailing,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  if (room != null || teacher != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        if (room != null) ...<Widget>[
                          const Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: Color(0xCCFFFFFF),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            room!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xE6FFFFFF),
                            ),
                          ),
                          const SizedBox(width: 14),
                        ],
                        if (teacher != null) ...<Widget>[
                          const Icon(
                            Icons.person_outline,
                            size: 14,
                            color: Color(0xCCFFFFFF),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            teacher!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xE6FFFFFF),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),
                  Container(height: 1, color: const Color(0x26FFFFFF)),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        timeText,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const Spacer(),
                      if (periodText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            periodText!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
