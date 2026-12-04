// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/pill_chip.dart';
import '../../providers/app_providers.dart';

enum _WeekMode { all, odd, even, custom }

class ManualAddPage extends ConsumerStatefulWidget {
  const ManualAddPage({super.key});

  @override
  ConsumerState<ManualAddPage> createState() => _ManualAddPageState();
}

class _ManualAddPageState extends ConsumerState<ManualAddPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _teacher = TextEditingController();
  final TextEditingController _room = TextEditingController();
  final TextEditingController _weeks = TextEditingController();

  int _weekday = 1;
  int _startPeriod = 1;
  int _endPeriod = 2;
  _WeekMode _mode = _WeekMode.all;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _teacher.dispose();
    _room.dispose();
    _weeks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semester = ref.watch(semesterProvider).valueOrNull;
    final totalWeeks = semester?.totalWeeks ?? 20;
    final template = ref.watch(scheduleTemplateProvider);
    final clock = ref.watch(semesterClockProvider);
    final currentWeek = clock?.clampWeek(clock.weekOf(DateTime.now())) ?? 1;
    final startTime = template.slotOf(_startPeriod)?.start;
    final endTime = template.slotOf(_endPeriod)?.end;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _Header(onCancel: () => Navigator.of(context).maybePop()),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: <Widget>[
                    Text(
                      '添加课程',
                      style: TextStyle(
                        fontSize: 36,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: context.primaryTextColor,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '填好上课时间与周次，就会出现在你的课表里。',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionLabel(index: 1, title: '基本信息'),
                    _buildBasicCard(context),
                    const SizedBox(height: 24),
                    SectionLabel(
                      index: 2,
                      title: '时间安排',
                      trailing: '按' + template.name + '计算',
                    ),
                    _buildTimeCard(context, template, startTime, endTime),
                    const SizedBox(height: 24),
                    SectionLabel(
                      index: 3,
                      title: '上课周次',
                      trailing: '当前第 ' + currentWeek.toString() + ' 周',
                    ),
                    _buildWeekCard(context, totalWeeks, currentWeek),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: '保存课程',
                      icon: Icons.check,
                      loading: _saving,
                      onPressed: _save,
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        '只保存在这台设备上 · 不上传任何信息',
                        style: TextStyle(
                          fontSize: 10,
                          color: context.faintTextColor,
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

  Widget _buildBasicCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.borderColor, width: 0.8),
        boxShadow: context.softShadow,
      ),
      child: Column(
        children: <Widget>[
          _Field(
            label: '课程名称',
            required: true,
            controller: _name,
            hint: '例如 大学物理',
          ),
          _line(context),
          _Field(label: '任课教师', controller: _teacher, hint: '选填'),
          _line(context),
          _Field(label: '上课教室', controller: _room, hint: '选填，例如 实验楼 C-203'),
        ],
      ),
    );
  }

  Widget _buildTimeCard(
    BuildContext context,
    ScheduleTemplate template,
    String? startTime,
    String? endTime,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.borderColor, width: 0.8),
        boxShadow: context.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              for (var weekday = 1; weekday <= 7; weekday++)
                Expanded(
                  child: _WeekdayPill(
                    weekday: weekday,
                    selected: _weekday == weekday,
                    onTap: () => setState(() => _weekday = weekday),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: context.borderColor),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppPalette.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '上课节次',
                style: TextStyle(
                  fontSize: 11,
                  color: context.secondaryTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onTap: _pickPeriods,
                  child: Row(
                    children: <Widget>[
                      Text(
                        '第 ' +
                            _startPeriod.toString() +
                            '-' +
                            _endPeriod.toString() +
                            ' 节',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.primaryTextColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: context.faintTextColor,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.primaryTintColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  (startTime ?? '--:--') + '  —  ' + (endTime ?? '--:--'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.primaryDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Icon(
                Icons.wb_sunny_outlined,
                size: 13,
                color: AppPalette.warning,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '当前使用' +
                      template.name +
                      (template.monthDayFrom == null
                          ? ''
                          : ' · ' + template.monthDayFrom! + ' 起生效'),
                  style: TextStyle(
                    fontSize: 10,
                    color: context.faintTextColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekCard(BuildContext context, int totalWeeks, int currentWeek) {
    final weeks = _previewWeeks(totalWeeks);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.borderColor, width: 0.8),
        boxShadow: context.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: context.pageBottomColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                for (final mode in _WeekMode.values)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _mode = mode),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: _mode == mode ? context.cardColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _mode == mode ? context.softShadow : null,
                        ),
                        child: Center(
                          child: Text(
                            _modeLabel(mode),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: _mode == mode
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _mode == mode
                                  ? AppPalette.primaryDeep
                                  : context.secondaryTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_mode == _WeekMode.custom)
            TextField(
              controller: _weeks,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: '例如 1-8,10-16',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            )
          else ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  _weekRangeText(weeks),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: context.primaryTextColor,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                Text(
                  weeks.length.toString() + ' 次课',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _modeLabel(_mode) + ' · 每' + weekdayName(_weekday) + '上课',
              style: TextStyle(fontSize: 11, color: context.secondaryTextColor),
            ),
            const SizedBox(height: 14),
            _WeekDots(
              totalWeeks: totalWeeks,
              weeks: weeks,
              currentWeek: currentWeek,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Icon(Icons.info_outline, size: 12, color: context.faintTextColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '支持「1-8,10-16」这类自定义周次，单双周会自动换算成具体周次。',
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color: context.faintTextColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context) =>
      Container(height: 1, color: context.borderColor);

  String _modeLabel(_WeekMode mode) {
    switch (mode) {
      case _WeekMode.all:
        return '全学期';
      case _WeekMode.odd:
        return '单周';
      case _WeekMode.even:
        return '双周';
      case _WeekMode.custom:
        return '自定义';
    }
  }

  Set<int> _previewWeeks(int totalWeeks) {
    switch (_mode) {
      case _WeekMode.all:
        return <int>{for (var week = 1; week <= totalWeeks; week++) week};
      case _WeekMode.odd:
        return <int>{for (var week = 1; week <= totalWeeks; week += 2) week};
      case _WeekMode.even:
        return <int>{for (var week = 2; week <= totalWeeks; week += 2) week};
      case _WeekMode.custom:
        return WeekParser.parse(_weeks.text).weeks;
    }
  }

  String _weekRangeText(Set<int> weeks) {
    if (weeks.isEmpty) {
      return '周次待填写';
    }
    final sorted = weeks.toList()..sort();
    final first = sorted.first;
    final last = sorted.last;
    final contiguous = last - first + 1 == sorted.length;
    if (contiguous) {
      return '第 ' + first.toString() + '-' + last.toString() + ' 周';
    }
    return '第 ' + first.toString() + '、…、' + last.toString() + ' 周';
  }

  Future<void> _pickPeriods() async {
    final picked = await showModalBottomSheet<List<int>>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _PeriodPickerSheet(
        start: _startPeriod,
        end: _endPeriod,
        template: ref.read(scheduleTemplateProvider),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _startPeriod = picked[0];
        _endPeriod = picked[1];
      });
    }
  }

  Future<void> _save() async {
    final semester = ref.read(semesterProvider).valueOrNull;
    if (semester == null) {
      _message('请先设置学期');
      return;
    }
    if (_name.text.trim().isEmpty) {
      _message('请填写课程名称');
      return;
    }
    final weeks = _previewWeeks(semester.totalWeeks);
    if (weeks.isEmpty) {
      _message('周次无法识别，请填写如 1-16 或 1-8,10-16');
      return;
    }
    setState(() => _saving = true);
    final course = Course(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      semesterId: semester.id,
      name: _name.text.trim(),
      teacher: _optional(_teacher.text),
      room: _optional(_room.text),
      weekday: _weekday,
      startPeriod: _startPeriod,
      endPeriod: _endPeriod,
      weeks: weeks,
      oddOnly: _mode == _WeekMode.odd,
      evenOnly: _mode == _WeekMode.even,
      source: CourseSource.manual,
      colorIndex: ref.read(activeCoursesProvider).length % 8,
      updatedAt: DateTime.now(),
    );
    await ref.read(coursesProvider.notifier).add(course);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  String? _optional(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          const PillChip(text: '手动录入', dense: false),
          const Spacer(),
          TextButton(
            onPressed: onCancel,
            child: Text(
              '取消',
              style: TextStyle(fontSize: 13, color: context.secondaryTextColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.hint,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                label,
                style: TextStyle(fontSize: 11, color: context.faintTextColor),
              ),
              if (required) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF5FF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '必填',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.primaryDeep,
                    ),
                  ),
                ),
              ],
            ],
          ),
          TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.primaryTextColor,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.only(top: 6, bottom: 2),
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: context.faintTextColor,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekdayPill extends StatelessWidget {
  const _WeekdayPill({
    required this.weekday,
    required this.selected,
    required this.onTap,
  });

  final int weekday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppPalette.primary : context.pageBottomColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected ? AppPalette.heroShadow : null,
          ),
          child: Column(
            children: <Widget>[
              Text(
                weekdayShortName(weekday),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : context.primaryTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                weekdayEn[weekday - 1],
                style: TextStyle(
                  fontSize: 7,
                  letterSpacing: 0.5,
                  color: selected
                      ? const Color(0xCCFFFFFF)
                      : context.faintTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({
    required this.totalWeeks,
    required this.weeks,
    required this.currentWeek,
  });

  final int totalWeeks;
  final Set<int> weeks;
  final int currentWeek;

  @override
  Widget build(BuildContext context) {
    final count = totalWeeks.clamp(1, 20);
    return Row(
      children: <Widget>[
        for (var week = 1; week <= count; week++)
          Expanded(
            child: Column(
              children: <Widget>[
                Container(
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: weeks.contains(week)
                        ? (week == currentWeek
                            ? AppPalette.primaryDeep
                            : const Color(0xFFBFD5FF))
                        : context.borderColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  week.toString(),
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: week == currentWeek
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: week == currentWeek
                        ? AppPalette.primaryDeep
                        : context.faintTextColor,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PeriodPickerSheet extends StatefulWidget {
  const _PeriodPickerSheet({
    required this.start,
    required this.end,
    required this.template,
  });

  final int start;
  final int end;
  final ScheduleTemplate template;

  @override
  State<_PeriodPickerSheet> createState() => _PeriodPickerSheetState();
}

class _PeriodPickerSheetState extends State<_PeriodPickerSheet> {
  late int _start = widget.start;
  late int _end = widget.end;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '选择节次',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.primaryTextColor,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: Row(
                children: <Widget>[
                  Expanded(child: _list(context, true)),
                  const SizedBox(width: 12),
                  Expanded(child: _list(context, false)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: '确定',
              onPressed: () => Navigator.pop(context, <int>[_start, _end]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, bool isStart) {
    final current = isStart ? _start : _end;
    return ListView.builder(
      itemCount: 12,
      itemBuilder: (context, index) {
        final period = index + 1;
        final slot = widget.template.slotOf(period);
        final selected = current == period;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: GestureDetector(
            onTap: () {
              setState(() {
                if (isStart) {
                  _start = period;
                  if (_end < _start) {
                    _end = _start;
                  }
                } else {
                  _end = period;
                  if (_end < _start) {
                    _start = _end;
                  }
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppPalette.primary : context.pageBottomColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: <Widget>[
                  Text(
                    '第 ' + period.toString() + ' 节',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : context.primaryTextColor,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    slot?.start ?? '',
                    style: TextStyle(
                      fontSize: 10,
                      color: selected
                          ? const Color(0xCCFFFFFF)
                          : context.faintTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
