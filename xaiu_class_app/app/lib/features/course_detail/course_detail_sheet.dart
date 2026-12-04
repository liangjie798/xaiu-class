// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/pill_chip.dart';
import '../../providers/app_providers.dart';

Future<void> showCourseDetail(BuildContext context, Course course) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: context.cardColor,
    builder: (sheetContext) => CourseDetailSheet(course: course),
  );
}

class CourseDetailSheet extends ConsumerWidget {
  const CourseDetailSheet({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final template = ref.watch(scheduleTemplateProvider);
    final start = template.slotOf(course.startPeriod)?.start ?? '--:--';
    final end = template.slotOf(course.endPeriod)?.end ?? '--:--';
    final startMinutes = template.slotOf(course.startPeriod)?.startMinutes;
    final endMinutes = template.slotOf(course.endPeriod)?.endMinutes;
    final duration = startMinutes == null || endMinutes == null
        ? null
        : endMinutes - startMinutes;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppPalette.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'COURSE DETAIL · 课程详情',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                    color: context.faintTextColor,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: context.pageBottomColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: context.secondaryTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                    ),
                    boxShadow: AppPalette.heroShadow,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    course.name.isEmpty ? '课' : course.name.substring(0, 1),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              course.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 24,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                color: context.primaryTextColor,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          if (course.source == CourseSource.sample) ...<Widget>[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '示例课程',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        <String>[
                          if (course.teacher != null) course.teacher!,
                          if (course.room != null) course.room!,
                        ].join(' · '),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                PillChip(
                  text: weekdayName(course.weekday),
                  background: context.primaryTintColor,
                  color: AppPalette.primaryDeep,
                ),
                PillChip(text: course.periodLabel),
                PillChip(text: courseWeeksLabel(course)),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.primaryTintColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD5E4FF)),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.access_time,
                      size: 22,
                      color: AppPalette.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          start + ' — ' + end,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: context.primaryTextColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          template.name +
                              (course.room == null ? '' : ' · ' + course.room!),
                          style: TextStyle(
                            fontSize: 11,
                            color: context.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (duration != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        duration.toString() + ' min',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: context.secondaryTextColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: _InfoTile(
                    icon: Icons.person_outline,
                    label: '任课教师',
                    value: course.teacher ?? '未填写',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.place_outlined,
                    label: '上课地点',
                    value: course.room ?? '未填写',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _InfoTile(
                    icon: Icons.calendar_month_outlined,
                    label: '上课周次',
                    value: courseWeeksLabel(course),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.info_outline,
                    label: '数据来源',
                    value: course.source.label,
                  ),
                ),
              ],
            ),
            if (course.source == CourseSource.sample) ...<Widget>[
              const SizedBox(height: 14),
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
                      '示例课程不代表真实课表，可在「我的 → 清除示例课程」移除',
                      style: TextStyle(
                        fontSize: 10,
                        color: context.faintTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            PrimaryButton(
              label: '在周课表中查看',
              icon: Icons.grid_view_rounded,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            if (course.source.isEditable) ...<Widget>[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => _delete(context, ref),
                  child: const Text(
                    '删除这门课',
                    style: TextStyle(fontSize: 12, color: AppPalette.danger),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            Center(
              child: Text(
                '非官方应用 · 课表信息请以教务系统为准',
                style: TextStyle(fontSize: 10, color: context.faintTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除这门课？'),
        content: Text(course.name),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(coursesProvider.notifier).remove(course.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: context.pageBottomColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: context.secondaryTextColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: context.faintTextColor),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.primaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
