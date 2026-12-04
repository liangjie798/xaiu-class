import 'dart:async';

// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/pill_chip.dart';
import '../../providers/auth_providers.dart';

/// 验证码输入页：6 格分离式输入框 + 重新发送倒计时。
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.email});

  final String email;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  static const int _length = 6;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  Timer? _timer;
  int _countdown = 60;
  bool _submitting = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _countdown = _countdown - 1);
      if (_countdown <= 0) {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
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
                    const PillChip(text: '邮箱验证码'),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: <Widget>[
                    Text(
                      '输入验证码',
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: context.primaryTextColor,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: context.secondaryTextColor,
                        ),
                        children: <InlineSpan>[
                          const TextSpan(text: '已发送至 '),
                          TextSpan(
                            text: widget.email,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: context.primaryTextColor,
                            ),
                          ),
                          const TextSpan(text: '，5 分钟内有效。'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    _OtpBoxes(
                      length: _length,
                      value: code,
                      hasError: _error != null,
                      controller: _controller,
                      focusNode: _focus,
                      onChanged: _onChanged,
                    ),
                    if (_error != null) ...<Widget>[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppPalette.danger,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Text(
                          '没收到？',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.secondaryTextColor,
                          ),
                        ),
                        TextButton(
                          onPressed: _countdown > 0 || _sending ? null : _resend,
                          child: Text(
                            _sending
                                ? '发送中…'
                                : (_countdown > 0
                                    ? '重新发送（' + _countdown.toString() + 's）'
                                    : '重新发送'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _countdown > 0
                                  ? context.faintTextColor
                                  : AppPalette.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '收不到邮件时，请检查垃圾邮件；校园邮箱可能需要先在网页端开启收信。',
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.6,
                        color: context.faintTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: PrimaryButton(
                  label: _submitting ? '正在登录…' : '登录',
                  loading: _submitting,
                  onPressed: code.length == _length && !_submitting ? _submit : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onChanged(String value) {
    setState(() {
      _error = null;
    });
    if (value.length == _length) {
      _submit();
    }
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    try {
      await ref.read(authProvider.notifier).client().sendCode(widget.email);
      if (!mounted) {
        return;
      }
      _startCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('验证码已重新发送')),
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

  Future<void> _submit() async {
    final code = _controller.text;
    if (code.length != _length || _submitting) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final notifier = ref.read(authProvider.notifier);
      final result = await notifier.client().login(widget.email, code);
      await notifier.save(result);
      if (!mounted) {
        return;
      }
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已登录：' + result.user.email)),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _submitting = false;
        });
      }
    }
  }
}

/// 6 格分离式验证码输入。
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.length,
    required this.value,
    required this.hasError,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final int length;
  final String value;
  final bool hasError;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (var index = 0; index < length; index++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == length - 1 ? 0 : 8),
                  child: _box(context, index),
                ),
              ),
          ],
        ),
        Positioned.fill(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            maxLength: length,
            autofillHints: const <String>[AutofillHints.oneTimeCode],
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: const TextStyle(color: Colors.transparent, height: 0.01),
            cursorColor: Colors.transparent,
            showCursor: false,
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _box(BuildContext context, int index) {
    final filled = index < value.length;
    final active = index == value.length && focusNode.hasFocus;
    final borderColor = hasError
        ? AppPalette.danger
        : (active
            ? AppPalette.primary
            : (filled ? const Color(0xFFBFD5FF) : context.borderColor));
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: 58,
      decoration: BoxDecoration(
        color: filled || active ? context.cardColor : context.pageBottomColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: active ? 1.6 : 1),
      ),
      alignment: Alignment.center,
      child: Text(
        filled ? value[index] : '',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: context.primaryTextColor,
        ),
      ),
    );
  }
}
