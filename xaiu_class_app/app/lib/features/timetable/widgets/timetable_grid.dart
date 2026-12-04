import 'dart:math' as math;

// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/utils/date_text.dart';
import '../../../providers/app_providers.dart';
import '../../course_detail/course_detail_sheet.dart';

const double _timeAxisWidth = 38;
const double _headerHeight = 54;
const double _minColumnWidth = 46;

/// 周课表网格。
class TimetableGrid extends ConsumerWidget {
  const TimetableGrid({
    super.key,
    required this.week,
    required this.template,
    required this.semester,
  });

  final int week;
  final ScheduleTemplate template;
  final Semester? semester;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocks = ref.watch(weekBlocksProvider(week));

    var periods = template.periodCount;
    if (periods < 1) {
      periods = 10;
    }
    for (final list in blocks.values) {
      for (final block in list) {
        if (block.endPeriod > periods) {
          periods = block.endPeriod;
        }
      }
    }
    final totalPeriods = periods;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - _timeAxisWidth;
        final columnWidth = math.max(_minColumnWidth, available / 7);
        final contentWidth = math.max(
          constraints.maxWidth,
          _timeAxisWidth + columnWidth * 7,
        );
        final bodyHeight = constraints.maxHeight - _headerHeight;
        final rowHeight = bodyHeight <= 0
            ? 60.0
            : math.max(58.0, bodyHeight / totalPeriods);

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: contentWidth,
            height: constraints.maxHeight,
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: _headerHeight,
                  child: _HeaderRow(
                    columnWidth: columnWidth,
                    week: week,
                    semester: semester,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: rowHeight * totalPeriods,
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _GridPainter(
                                rows: totalPeriods,
                                rowHeight: rowHeight,
                                columns: 7,
                                leftInset: _timeAxisWidth,
                                lineColor: context.borderColor,
                              ),
                            ),
                          ),
                          ..._buildTodayColumn(
                            context,
                            columnWidth,
                            rowHeight,
                            totalPeriods,
                          ),
                          ..._buildWeekendHint(
                            context,
                            blocks,
                            columnWidth,
                            rowHeight,
                          ),
                          ..._buildTimeAxis(context, totalPeriods, rowHeight),
                          ..._buildBlocks(
                            context,
                            blocks,
                            columnWidth,
                            rowHeight,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildTodayColumn(
    BuildContext context,
    double columnWidth,
    double rowHeight,
    int periods,
  ) {
    final today = DateTime.now().weekday;
    return <Widget>[
      Positioned(
        left: _timeAxisWidth + (today - 1) * columnWidth,
        top: 0,
        width: columnWidth,
        height: rowHeight * periods,
        child: IgnorePointer(
          child: Container(color: context.primaryTintColor),
        ),
      ),
    ];
  }

  List<Widget> _buildWeekendHint(
    BuildContext context,
    Map<int, List<CourseBlock>> blocks,
    double columnWidth,
    double rowHeight,
  ) {
    final saturday = blocks[6] ?? const <CourseBlock>[];
    final sunday = blocks[7] ?? const <CourseBlock>[];
    if (saturday.isNotEmpty || sunday.isNotEmpty) {
      return const <Widget>[];
    }
    return <Widget>[
      Positioned(
        left: _timeAxisWidth + 4.4 * columnWidth,
        top: rowHeight * 3,
        width: columnWidth * 2.1,
        height: rowHeight * 2,
        child: IgnorePointer(
          child: Center(
            child: Text(
              '没有课\n也很好',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 1.5,
                color: context.faintTextColor,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildTimeAxis(
    BuildContext context,
    int periods,
    double rowHeight,
  ) {
    final widgets = <Widget>[];
    for (var index = 0; index < periods; index++) {
      final slot = template.slotOf(index + 1);
      widgets.add(Positioned(
        left: 0,
        top: index * rowHeight,
        width: _timeAxisWidth,
        height: rowHeight,
        child: Padding(
          padding: const EdgeInsets.only(top: 6, right: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                (index + 1).toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.secondaryTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                slot?.start ?? '--:--',
                style: TextStyle(fontSize: 8.5, color: context.faintTextColor),
              ),
            ],
          ),
        ),
      ));
    }
    return widgets;
  }

  List<Widget> _buildBlocks(
    BuildContext context,
    Map<int, List<CourseBlock>> blocks,
    double columnWidth,
    double rowHeight,
  ) {
    final widgets = <Widget>[];
    for (var weekday = 1; weekday <= 7; weekday++) {
      final list = blocks[weekday] ?? const <CourseBlock>[];
      for (final block in list) {
        final left = _timeAxisWidth +
            (weekday - 1) * columnWidth +
            block.leftFactor * columnWidth +
            2;
        final width = block.widthFactor * columnWidth - 4;
        widgets.add(Positioned(
          left: left,
          top: (block.startPeriod - 1) * rowHeight + 3,
          width: width,
          height: block.span * rowHeight - 6,
          child: _CourseCell(
            block: block,
            onTap: () => showCourseDetail(context, block.course),
          ),
        ));
      }
    }
    return widgets;
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.columnWidth,
    required this.week,
    required this.semester,
  });

  final double columnWidth;
  final int week;
  final Semester? semester;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final children = <Widget>[
      SizedBox(
        width: _timeAxisWidth,
        child: Center(
          child: Text(
            '节次',
            style: TextStyle(fontSize: 9, color: context.faintTextColor),
          ),
        ),
      ),
    ];
    for (var weekday = 1; weekday <= 7; weekday++) {
      final date = semester?.dateOf(week, weekday);
      final isToday = date != null &&
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      children.add(SizedBox(
        width: columnWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              weekdayShortName(weekday),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.secondaryTextColor,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? AppPalette.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                date == null ? '' : date.day.toString(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isToday ? Colors.white : context.faintTextColor,
                ),
              ),
            ),
          ],
        ),
      ));
    }
    return Row(children: children);
  }
}

class _CourseCell extends StatelessWidget {
  const _CourseCell({required this.block, required this.onTap});

  final CourseBlock block;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final course = block.course;
    final compact = block.colCount > 1 || block.span <= 1;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(compact ? 5 : 7, 6, 4, 5),
        decoration: BoxDecoration(
          color: context.courseBackground(course.colorIndex),
          borderRadius: BorderRadius.circular(10),
          border: Border(
            left: BorderSide(
              color: context.courseAccentColor(course.colorIndex),
              width: 2.5,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              course.name,
              maxLines: block.span >= 2 ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 9.5 : 11,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: context.courseForeground(course.colorIndex),
              ),
            ),
            const Spacer(),
            if (course.room != null && !compact)
              Text(
                course.room!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 8.5,
                  color: context.courseForeground(course.colorIndex),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.rows,
    required this.rowHeight,
    required this.columns,
    required this.leftInset,
    required this.lineColor,
  });

  final int rows;
  final double rowHeight;
  final int columns;
  final double leftInset;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;
    for (var row = 0; row <= rows; row++) {
      final y = row * rowHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final columnWidth = (size.width - leftInset) / columns;
    for (var column = 0; column <= columns; column++) {
      final x = leftInset + column * columnWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.rows != rows ||
        oldDelegate.rowHeight != rowHeight ||
        oldDelegate.lineColor != lineColor;
  }
}
