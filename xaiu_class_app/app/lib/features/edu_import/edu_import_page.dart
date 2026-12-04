// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/pill_chip.dart';
import '../../data/sources/zf/zf_client.dart';
import '../../data/sources/zf/zf_exception.dart';
import '../../data/sources/zf/zf_semester.dart';
import '../../providers/app_providers.dart';
import 'edu_preview_page.dart';

/// 教务登录页：只负责登录与拉取，导入策略交给预览页。
class EduImportPage extends ConsumerStatefulWidget {
  const EduImportPage({super.key});

  @override
  ConsumerState<EduImportPage> createState() => _EduImportPageState();
}

class _EduImportPageState extends ConsumerState<EduImportPage> {
  final TextEditingController _studentId = TextEditingController();
  final TextEditingController _password = TextEditingController();
  late ZfTerm _term = ZfTerm.guess(DateTime.now());
  bool _loading = false;
  bool _obscure = true;
  ZfException? _error;

  @override
  void dispose() {
    _studentId.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _Header(onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: <Widget>[
                    Text(
                      '登录教务',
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
                      '用学号密码登录正方教务，自动读取本学期课表。',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: context.borderColor, width: 0.8),
                        boxShadow: context.softShadow,
                      ),
                      child: Column(
                        children: <Widget>[
                          _InputRow(
                            label: '学号',
                            controller: _studentId,
                            hint: '教务系统的登录账号',
                            keyboardType: TextInputType.number,
                          ),
                          Container(height: 1, color: context.borderColor),
                          _InputRow(
                            label: '密码',
                            controller: _password,
                            hint: '初始密码为 Xaiu# 加身份证后六位',
                            obscure: _obscure,
                            suffix: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                                color: context.faintTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _pickTerm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: context.cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: context.borderColor, width: 0.8),
                          boxShadow: context.softShadow,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: context.secondaryTextColor,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '学年学期',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: context.faintTextColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _term.xnm.toString() +
                                      '-' +
                                      (_term.xnm + 1).toString() +
                                      ' · ' +
                                      _term.xqmText,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: context.primaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: context.faintTextColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_error != null) ...<Widget>[
                      const SizedBox(height: 16),
                      _ErrorCard(error: _error!),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: '登录并获取课表',
                      icon: Icons.cloud_download_outlined,
                      loading: _loading,
                      onPressed: _loading ? null : _submit,
                    ),
                    const SizedBox(height: 14),
                    _PrivacyNote(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickTerm() async {
    final terms = ZfTerm.options(DateTime.now());
    final picked = await showModalBottomSheet<ZfTerm>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final term in terms)
              ListTile(
                title: Text(
                  term.xnm.toString() +
                      '-' +
                      (term.xnm + 1).toString() +
                      ' · ' +
                      term.xqmText,
                ),
                trailing: term.xqm == _term.xqm && term.xnm == _term.xnm
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(sheetContext, term),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _term = picked);
    }
  }

  Future<void> _submit() async {
    final semester = ref.read(semesterProvider).valueOrNull;
    if (semester == null) {
      setState(() => _error = const ZfException(
            ZfErrorKind.unknown,
            '还没有设置学期，请先到「我的 → 学期设置」',
          ));
      return;
    }
    if (_studentId.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = const ZfException(
            ZfErrorKind.auth,
            '请填写学号与密码',
          ));
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final client = ZfClient();
    try {
      await client.login(
        studentId: _studentId.text.trim(),
        password: _password.text,
      );
      final result = await client.fetchTimetable(
        semesterId: semester.id,
        xnm: _term.xnm.toString(),
        xqm: _term.xqm.toString(),
        colorOffset: ref.read(activeCoursesProvider).length,
      );
      await ref.read(semesterProvider.notifier).save(
            semester.copyWith(
              xnm: _term.xnm.toString(),
              xqm: _term.xqm.toString(),
            ),
          );
      if (!mounted) {
        return;
      }
      _password.clear();
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EduPreviewPage(
            courses: result.courses,
            skipped: result.skipped,
            term: _term,
            studentId: _studentId.text.trim(),
          ),
        ),
      );
    } on ZfException catch (error) {
      if (mounted) {
        setState(() => _error = error);
      }
    } finally {
      await client.logout();
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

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
              onTap: onBack,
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
          const PillChip(text: '教务导入'),
          const Spacer(),
          TextButton(
            onPressed: onBack,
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

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.label,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(fontSize: 11, color: context.faintTextColor),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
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
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: context.faintTextColor,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              if (suffix != null) suffix!,
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.error});

  final ZfException error;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.error_outline, size: 16, color: AppPalette.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  error.message,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB91C1C),
                  ),
                ),
                if (error.detail != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    error.detail!,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.4,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.lock_outline, size: 13, color: context.faintTextColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '密码只用于这一次登录，不保存、不上传；课表拉取完成后会话即销毁。',
            style: TextStyle(
              fontSize: 10,
              height: 1.5,
              color: context.faintTextColor,
            ),
          ),
        ),
      ],
    );
  }
}
