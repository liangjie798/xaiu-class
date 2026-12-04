// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/utils/date_text.dart';
import '../../course_detail/course_detail_sheet.dart';

/// 今日课程时间轴里的一行。
class CourseTimelineTile extends StatelessWidget {
  const CourseTimelineTile({
    super.key,
    required this.course,
    required this.template,
    required this.date,
    required this.isLast,
    this.isNext = false,
    this.isPast = false,
  });

  final Course course;
  final ScheduleTemplate template;
  final DateTime date;
  final bool isLast;
  final bool isNext;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final start = template.startTimeOf(course.startPeriod, date);
    final end = template.endTimeOf(course.endPeriod, date);
    final accent = context.courseAccentColor(course.colorIndex);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 54,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    clockText(start),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    clockText(end),
                    style: TextStyle(
                      fontSize: 11,
                      color: context.faintTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 18,
            child: Column(
              children: <Widget>[
                const SizedBox(height: 11),
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: isNext ? AppPalette.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: accent, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: context.borderColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CourseCard(
                course: course,
                accent: accent,
                isNext: isNext,
                isPast: isPast,
                subtitle: _subtitle(),
                badge: _badge(),
                onTap: () => showCourseDetail(context, course),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle() {
    final parts = <String>[
      if (course.room != null) course.room!,
      if (course.teacher != null) course.teacher!,
    ];
    return parts.isEmpty ? course.periodLabel : parts.join(' · ');
  }

  String? _badge() {
    if (isNext) {
      return '下一节';
    }
    if (course.oddOnly) {
      return '单周';
    }
    if (course.evenOnly) {
      return '双周';
    }
    return null;
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.accent,
    required this.isNext,
    required this.isPast,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  final Course course;
  final Color accent;
  final bool isNext;
  final bool isPast;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.cardColor,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isNext ? const Color(0xFFBFD5FF) : context.borderColor,
              width: 0.9,
            ),
            boxShadow: context.softShadow,
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 3,
                height: 38,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            course.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.primaryTextColor,
                            ),
                          ),
                        ),
                        if (badge != null) ...<Widget>[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isNext
                                  ? AppPalette.primarySoft
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badge!,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isNext
                                    ? AppPalette.primaryDeep
                                    : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _Trailing(
                isNext: isNext,
                isPast: isPast,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({required this.isNext, required this.isPast});

  final bool isNext;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    if (isNext) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: AppPalette.primarySoft,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.arrow_forward,
          size: 14,
          color: AppPalette.primaryDeep,
        ),
      );
    }
    if (isPast) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: Color(0xFFE7F8F0),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 14, color: AppPalette.success),
      );
    }
    return Icon(
      Icons.chevron_right,
      size: 20,
      color: context.faintTextColor,
    );
  }
}
