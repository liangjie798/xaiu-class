// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xaiu_core/xaiu_core.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/utils/date_text.dart';
import '../../core/widgets/app_background.dart';
import '../../data/local/edu_prefs.dart';
import '../../core/widgets/pill_chip.dart';
import '../../providers/app_info_provider.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_providers.dart';
import '../auth/login_page.dart';
import '../permission/permission_dialog.dart';
import '../update/update_prompt.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final semester = ref.watch(semesterProvider).valueOrNull;
    final template = ref.watch(scheduleTemplateProvider);
    final courses = ref.watch(coursesProvider).valueOrNull ?? const <Course>[];
    final sampleCount =
        courses.where((course) => course.source == CourseSource.sample).length;
    final backup = ref.watch(eduPrefsProvider).loadBackup();
    final auth = ref.watch(authProvider);
    final version = ref.watch(appVersionProvider).valueOrNull ?? '—';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: <Widget>[
              Row(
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
                  const PillChip(text: '非官方'),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                '我的',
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
                'v0.1.0 · 所有数据只保存在这台设备上',
                style: TextStyle(fontSize: 13, color: context.secondaryTextColor),
              ),
              const SizedBox(height: 24),
              const SectionLabel(index: 1, title: '账号'),
              _Card(
                children: <Widget>[
                  if (!auth.isLoggedIn)
                    _Row(
                      label: '登录账号',
                      value: '邮箱验证码登录',
                      trailing: '登录',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginPage(),
                        ),
                      ),
                    )
                  else ...<Widget>[
                    _Row(
                      label: '当前账号',
                      value: auth.email ?? '',
                    ),
                    _divider(context),
                    _Row(
                      label: '注销账号',
                      value: '删除云端数据',
                      trailing: '注销',
                      danger: true,
                      onTap: () => _deleteAccount(context, ref),
                    ),
                    _divider(context),
                    _Row(
                      label: '退出登录',
                      value: '本机课表保留',
                      trailing: '退出',
                      onTap: () => ref.read(authProvider.notifier).logout(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              const SectionLabel(index: 2, title: '学期'),
              _Card(
                children: <Widget>[
                  _Row(
                    label: '学期名称',
                    value: semester?.name ?? '未设置',
                  ),
                  _divider(context),
                  _Row(
                    label: '第 1 教学周',
                    value: semester == null
                        ? '未设置'
                        : dateOnlyIso(semester.firstMonday) +
                            ' · ' +
                            weekdayName(semester.firstMonday.weekday),
                  ),
                  _divider(context),
                  _Row(
                    label: '总周数',
                    value: (semester?.totalWeeks ?? 20).toString() + ' 周',
                    trailing: '编辑',
                    onTap: () => _editSemester(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionLabel(index: 3, title: '作息'),
              _Card(
                children: <Widget>[
                  _Row(
                    label: '当前作息',
                    value: template.name,
                    trailing: '切换',
                    onTap: () => _pickTemplate(context, ref, settings.templateMode),
                  ),
                  _divider(context),
                  _Row(
                    label: '生效规则',
                    value: settings.templateMode == AppTemplateMode.auto
                        ? '5 月—9 月夏季，10 月—次年 4 月冬季'
                        : '已手动锁定',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionLabel(index: 4, title: '外观'),
              _Card(
                children: <Widget>[
                  _Row(
                    label: '主题',
                    value: _themeLabel(settings.themeMode),
                    trailing: '切换',
                    onTap: () => _pickTheme(context, ref, settings.themeMode),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionLabel(index: 5, title: '数据'),
              _Card(
                children: <Widget>[
                  if (backup != null) ...<Widget>[
                    _Row(
                      label: '恢复导入前的课表',
                      value: dateOnlyIso(backup.at) +
                          ' · ' +
                          backup.count.toString() +
                          ' 门',
                      trailing: '恢复',
                      onTap: () => _restoreBackup(context, ref, backup),
                    ),
                    _divider(context),
                  ],
                  if (sampleCount > 0) ...<Widget>[
                    _Row(
                      label: '示例课程',
                      value: sampleCount.toString() + ' 门',
                      trailing: '清除',
                      onTap: () => _clearSample(context, ref),
                    ),
                    _divider(context),
                  ],
                  _Row(
                    label: '清空全部数据',
                    value: '课程、学期与设置',
                    trailing: '清空',
                    danger: true,
                    onTap: () => _clearAll(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionLabel(index: 6, title: '关于'),
              _Card(
                children: <Widget>[
                  _Row(
                    label: '关于本应用',
                    value: '非官方 · 本地优先',
                    trailing: '查看',
                    onTap: () => _about(context),
                  ),
                  _divider(context),
                  _Row(
                    label: '权限与数据',
                    value: '网络 · 本地存储',
                    trailing: '查看',
                    onTap: () => showPermissionDialog(context),
                  ),
                  _divider(context),
                  _Row(
                    label: '检查更新',
                    value: '当前 ' + version,
                    trailing: '检查',
                    onTap: () => checkForUpdate(context, ref, manual: true),
                  ),
                  _divider(context),
                  _Row(label: '版本', value: version),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '非官方应用，与西安外事学院无隶属关系。\n课表、作息与校历请以教务系统为准。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.6,
                  color: context.faintTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider(BuildContext context) => Container(
        height: 0.8,
        color: context.borderColor,
      );

  String _themeLabel(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return '跟随系统';
      case AppThemeMode.light:
        return '浅色';
      case AppThemeMode.dark:
        return '深色';
    }
  }

  String _templateLabel(AppTemplateMode mode) {
    switch (mode) {
      case AppTemplateMode.auto:
        return '自动（按日期切换冬夏）';
      case AppTemplateMode.winter:
        return '锁定冬季作息';
      case AppTemplateMode.summer:
        return '锁定夏季作息';
    }
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final state = ref.read(authProvider);
    final token = state.token;
    if (token == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('注销账号？'),
        content: const Text('云端账号与课表会被删除，无法恢复。本机课表不受影响。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('注销'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(authProvider.notifier).client().deleteAccount(token);
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('账号已注销')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  Future<void> _restoreBackup(
    BuildContext context,
    WidgetRef ref,
    CourseBackup backup,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('恢复导入前的课表？'),
        content: Text(
          '将把课表恢复为 ' +
              dateOnlyIso(backup.at) +
              ' 备份的 ' +
              backup.count.toString() +
              ' 门课程，当前课表会被覆盖。',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('恢复'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(coursesProvider.notifier).replaceAll(backup.courses);
    await ref.read(eduPrefsProvider).clearBackup();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已恢复到导入前的课表')),
      );
    }
  }

  Future<void> _clearSample(BuildContext context, WidgetRef ref) async {
    await ref.read(coursesProvider.notifier).removeBySource(CourseSource.sample);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('示例课程已清除')),
      );
    }
  }

  Future<void> _editSemester(BuildContext context, WidgetRef ref) async {
    final current = ref.read(semesterProvider).valueOrNull;
    final controller = TextEditingController(text: current?.name ?? '当前学期');
    var firstMonday = current?.firstMonday ?? mondayOfWeek(DateTime.now());
    var totalWeeks = current?.totalWeeks ?? 20;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (builderContext, setLocal) {
            return AlertDialog(
              title: const Text('学期设置'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: '学期名称',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: builderContext,
                          initialDate: firstMonday,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                          helpText: '选择第 1 教学周的周一',
                        );
                        if (picked != null) {
                          setLocal(() {
                            firstMonday =
                                DateTime(picked.year, picked.month, picked.day);
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: '第 1 教学周周一',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          children: <Widget>[
                            Text(dateOnlyIso(firstMonday)),
                            const Spacer(),
                            const Icon(Icons.edit_calendar_outlined, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Text('总周数'),
                        const Spacer(),
                        IconButton(
                          onPressed: totalWeeks > 10
                              ? () => setLocal(() => totalWeeks--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(totalWeeks.toString()),
                        IconButton(
                          onPressed: totalWeeks < 30
                              ? () => setLocal(() => totalWeeks++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );

    final name = controller.text.trim();
    controller.dispose();
    if (saved != true || !context.mounted) {
      return;
    }
    final updated = Semester(
      id: current?.id ?? 'sem-' + dateOnlyIso(firstMonday),
      name: name.isEmpty ? '当前学期' : name,
      firstMonday: firstMonday,
      totalWeeks: totalWeeks,
      xnm: current?.xnm,
      xqm: current?.xqm,
    );
    await ref.read(semesterProvider.notifier).save(updated);
  }

  Future<void> _pickTemplate(
    BuildContext context,
    WidgetRef ref,
    AppTemplateMode current,
  ) async {
    final selected = await showModalBottomSheet<AppTemplateMode>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final mode in AppTemplateMode.values)
              ListTile(
                title: Text(_templateLabel(mode)),
                trailing: mode == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheetContext, mode),
              ),
          ],
        ),
      ),
    );
    if (selected != null) {
      await ref.read(settingsProvider.notifier).setTemplateMode(selected);
    }
  }

  Future<void> _pickTheme(
    BuildContext context,
    WidgetRef ref,
    AppThemeMode current,
  ) async {
    final selected = await showModalBottomSheet<AppThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final mode in AppThemeMode.values)
              ListTile(
                title: Text(_themeLabel(mode)),
                trailing: mode == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheetContext, mode),
              ),
          ],
        ),
      ),
    );
    if (selected != null) {
      await ref.read(settingsProvider.notifier).setThemeMode(selected);
    }
  }

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('清空全部数据？'),
        content: const Text('课程、学期配置与偏好设置都会被删除，且无法恢复。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(coursesProvider.future);
    await ref.read(coursesProvider.notifier).clear();
    await ref.read(semesterProvider.notifier).clear();
    await ref.read(settingsProvider.notifier).resetOnboarding();
  }

  Future<void> _about(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('关于西外课表'),
        content: const SingleChildScrollView(
          child: Text(
            '版本 0.7.0\n\n'
            '一个为西安外事学院学生做的课表工具，非官方应用，与学校无隶属关系。\n\n'
            '本版本支持手动录入与正方教务导入；账号密码只在登录时使用，'
            '不保存、不上传，课表仅存在本机。\n\n'
            '作息时间来自学校公开的冬夏作息表；夏季作息第 5 节之后的时段尚待公布。\n\n'
            '课表信息请以教务系统为准。',
            style: TextStyle(height: 1.6),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.borderColor, width: 0.8),
        boxShadow: context.softShadow,
      ),
      child: Column(children: children),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final String label;
  final String value;
  final String? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: danger ? AppPalette.danger : context.primaryTextColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  color: context.secondaryTextColor,
                ),
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              Text(
                trailing!,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.primary,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: context.faintTextColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
