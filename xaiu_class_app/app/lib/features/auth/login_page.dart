// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/pill_chip.dart';
import '../../providers/auth_providers.dart';
import 'otp_page.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.showSkip = false});

  /// 开屏后自动展示时，允许用户先跳过（服务未部署或暂不想登录）。
  final bool showSkip;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController _email = TextEditingController();
  bool _sending = false;
  String? _error;

  bool get _configured => AppConfig.apiBaseUrl.isNotEmpty;

  @override
  void dispose() {
    _email.dispose();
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
              Padding(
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
                    const PillChip(text: '账号'),
                    const Spacer(),
                    if (widget.showSkip)
                      TextButton(
                        onPressed: _skip,
                        child: Text(
                          '先不登录',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.secondaryTextColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: <Widget>[
                    Text(
                      '登录',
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
                      '用邮箱验证码登录，课表可以跨设备同步。',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (!_configured) ...<Widget>[
                      const _Notice(
                        text: '账号服务尚未部署：请先在 AppConfig.apiBaseUrl 填入服务器地址。',
                      ),
                      const SizedBox(height: 16),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: context.borderColor, width: 0.8),
                        boxShadow: context.softShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SizedBox(height: 14),
                          Text(
                            '邮箱',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.faintTextColor,
                            ),
                          ),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const <String>[AutofillHints.email],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: context.primaryTextColor,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              hintText: 'name@example.com',
                              contentPadding: EdgeInsets.only(top: 6, bottom: 14),
                              border: InputBorder.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...<Widget>[
                      const SizedBox(height: 14),
                      _Notice(text: _error!),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _sending ? '正在发送…' : '发送验证码',
                      loading: _sending,
                      onPressed: _configured && !_sending ? _sendCode : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '我们只保存邮箱用于登录，不会发送营销邮件；验证码 5 分钟内有效。',
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.5,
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

  Future<void> _skip() async {
    await ref.read(authPromptSkippedProvider.notifier).skip();
    if (!mounted) {
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      setState(() => _error = '邮箱格式不正确');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).client().sendCode(email);
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => OtpPage(email: email)),
      );
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.info_outline, size: 14, color: AppPalette.danger),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Color(0xFFB91C1C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
