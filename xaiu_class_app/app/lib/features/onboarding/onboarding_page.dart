// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../data/seed/sample_courses.dart';
import '../../providers/app_providers.dart';

/// 首次启动：确认学期基准日期。这是所有周次功能的地基。
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final TextEditingController _name = TextEditingController(text: _defaultSemesterName());
  DateTime _firstMonday = mondayOfWeek(DateTime.now());
  int _totalWeeks = 20;
  bool _seedSample = true;
  bool _saving = false;

  static String _defaultSemesterName() {
    final now = DateTime.now();
    final year = now.month >= 8 ? now.year : now.year - 1;
    return '$year-${year + 1} 学年第一学期';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppPalette.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.calendar_month, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              '西外课表',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: context.primaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '非官方应用 · 数据只存在本机 · 不上传任何信息',
              style: TextStyle(fontSize: 12, color: context.secondaryTextColor),
            ),
            const SizedBox(height: 26),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '先确认学期',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '第 1 教学周的周一决定了「第几周」的计算，填错了课表会整体偏移。',
                    style: TextStyle(fontSize: 12, color: context.secondaryTextColor),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: '学期名称',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickFirstMonday,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '第 1 教学周周一',
                        border: OutlineInputBorder(),
                      ),
                      child: Row(
                        children: <Widget>[
                          Text(
                            '${dateOnlyIso(_firstMonday)} · ${weekdayName(_firstMonday.weekday)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: context.primaryTextColor,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.edit_calendar_outlined,
                              size: 18, color: context.secondaryTextColor),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Text('总教学周数',
                          style: TextStyle(fontSize: 14, color: context.primaryTextColor)),
                      const Spacer(),
                      IconButton(
                        onPressed: _totalWeeks > 10
                            ? () => setState(() => _totalWeeks--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text(
                        _totalWeeks.toString(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: context.primaryTextColor,
                        ),
                      ),
                      IconButton(
                        onPressed: _totalWeeks < 30
                            ? () => setState(() => _totalWeeks++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile.adaptive(
                value: _seedSample,
                onChanged: (value) => setState(() => _seedSample = value),
                title: const Text('先放几门示例课程'),
                subtitle: const Text('方便立刻看到课表效果，可在「我的」里一键清除'),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: _saving ? '正在准备…' : '开始使用',
              loading: _saving,
              onPressed: _saving ? null : _start,
            ),
            const SizedBox(height: 12),
            Text(
              '继续即表示同意：本应用与西安外事学院无隶属关系，课表信息以教务系统为准。',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: context.secondaryTextColor, height: 1.5),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Future<void> _pickFirstMonday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _firstMonday,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: '选择第 1 教学周的周一',
    );
    if (picked != null && mounted) {
      setState(() => _firstMonday = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _start() async {
    setState(() => _saving = true);
    final name = _name.text.trim().isEmpty ? _defaultSemesterName() : _name.text.trim();
    final semester = Semester(
      id: 'sem-${dateOnlyIso(_firstMonday)}',
      name: name,
      firstMonday: _firstMonday,
      totalWeeks: _totalWeeks,
    );
    await ref.read(semesterProvider.notifier).save(semester);
    if (_seedSample) {
      await ref.read(coursesProvider.future);
      await ref.read(coursesProvider.notifier).addAll(buildSampleCourses(semester.id));
    }
    await ref.read(settingsProvider.notifier).completeOnboarding();
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
  }
}
