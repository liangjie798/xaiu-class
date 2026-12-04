// ignore_for_file: prefer_single_quotes, prefer_adjacent_string_concatenation

import 'dart:async';
import 'dart:convert';

// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../data/sources/zf/zf_html_parser.dart';
import '../../data/sources/zf/zf_parser.dart';
import '../../data/sources/zf/zf_semester.dart';
import '../../providers/app_providers.dart';
import 'edu_preview_page.dart';

/// 教务导入：内置 WebView 打开学校教务，用户自己登录，
/// 点「识别导课」时在页面内用已登录的 Cookie 拉课表。
class EduImportPage extends ConsumerStatefulWidget {
  const EduImportPage({super.key});

  @override
  ConsumerState<EduImportPage> createState() => _EduImportPageState();
}

class _EduImportPageState extends ConsumerState<EduImportPage> {
  late final WebViewController _controller;
  late String _baseUrl;
  late ZfTerm _term;
  Completer<String>? _messageCompleter;
  bool _busy = false;
  double _progress = 0;
  String? _error;
  String? _hint;

  @override
  void initState() {
    super.initState();
    _baseUrl = ref.read(eduPrefsProvider).baseUrl;
    _term = ZfTerm.guess(DateTime.now());
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'ImportBridge',
        onMessageReceived: _onBridgeMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) {
              setState(() => _progress = value / 100);
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() => _progress = 1);
            }
          },
          onWebResourceError: (error) {
            if ((error.isForMainFrame ?? true) && mounted) {
              setState(() => _error = '网页加载失败：' + error.description);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(_baseUrl));
  }

  void _onBridgeMessage(JavaScriptMessage message) {
    final completer = _messageCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete(message.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ColoredBox(
        color: const Color(0xFFF4F7FC),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _header(context),
              _termRow(context),
              if (_progress > 0 && _progress < 1)
                LinearProgressIndicator(
                  value: _progress,
                  minHeight: 2,
                  backgroundColor: Colors.transparent,
                ),
              Expanded(
                child: Stack(
                  children: <Widget>[
                    WebViewWidget(controller: _controller),
                    if (_busy)
                      const ColoredBox(
                        color: Color(0x33000000),
                        child: Center(
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 18,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                  SizedBox(width: 12),
                                  Text('正在识别课表…'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (_error != null) _errorBanner(context),
              _toolbar(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: () async {
              final canBack = await _controller.canGoBack();
              if (!mounted) {
                return;
              }
              if (canBack) {
                await _controller.goBack();
                return;
              }
              Navigator.of(this.context).maybePop();
            },
            icon: Icon(
              Icons.arrow_back,
              size: 20,
              color: context.primaryTextColor,
            ),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  '西安外事学院',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.primaryTextColor,
                  ),
                ),
                Text(
                  '教务系统导入',
                  style: TextStyle(fontSize: 10, color: context.faintTextColor),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _editBaseUrl,
            child: const Text('网址有误?', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _termRow(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              onTap: _pickTerm,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: context.primaryTintColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 14,
                      color: AppPalette.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _term.xnm.toString() +
                            '-' +
                            (_term.xnm + 1).toString() +
                            ' · ' +
                            _term.xqmText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.primaryDeep,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.expand_more,
                      size: 16,
                      color: context.faintTextColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _explainFlow,
            child: Icon(
              Icons.help_outline,
              size: 18,
              color: context.faintTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEF2F2),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.error_outline, size: 15, color: AppPalette.danger),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Color(0xFFB91C1C),
                  ),
                ),
                if (_hint != null)
                  Text(
                    _hint!,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.4,
                      color: Color(0xFFDC2626),
                    ),
                  ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() {
              _error = null;
              _hint = null;
            }),
            child: Icon(Icons.close, size: 15, color: context.faintTextColor),
          ),
        ],
      ),
    );
  }

  Widget _toolbar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ToolButton(
              icon: Icons.refresh,
              label: '刷新',
              onTap: () => _controller.reload(),
            ),
          ),
          Expanded(
            child: _ToolButton(
              icon: Icons.person_outline,
              label: '填充学号',
              onTap: _fillStudentId,
            ),
          ),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _busy ? null : _recognize,
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[AppPalette.primary, AppPalette.primaryDeep],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppPalette.heroShadow,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.auto_awesome, size: 18, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      '识别导课',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
                trailing: term.xnm == _term.xnm && term.xqm == _term.xqm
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

  Future<void> _editBaseUrl() async {
    final controller = TextEditingController(text: _baseUrl);
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('教务系统地址'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              '页面打不开或提示地址错误时，可以在这里换成学校当前可用的地址。',
              style: TextStyle(fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: '地址',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('打开'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved == null || saved.isEmpty || !mounted) {
      return;
    }
    var url = saved;
    if (!url.startsWith('http')) {
      url = 'https://' + url;
    }
    await ref.read(eduPrefsProvider).saveBaseUrl(url);
    if (!mounted) {
      return;
    }
    setState(() {
      _baseUrl = url;
      _error = null;
    });
    await _controller.loadRequest(Uri.parse(url));
  }

  Future<void> _fillStudentId() async {
    var studentId = ref.read(eduPrefsProvider).studentId;
    if (studentId.isEmpty) {
      final input = await _askStudentId();
      if (input == null || input.isEmpty) {
        return;
      }
      studentId = input;
      await ref.read(eduPrefsProvider).saveStudentId(studentId);
    }
    final js =
        "(function(){ var v = '" + studentId + "';" +
        "var inputs = document.querySelectorAll('input[name=\"yhm\"], #yhm, input[type=\"text\"]');" +
        "if (inputs && inputs.length) { inputs[0].value = v;" +
        " inputs[0].dispatchEvent(new Event('input', {bubbles: true}));" +
        " inputs[0].dispatchEvent(new Event('change', {bubbles: true})); }" +
        "var pwd = document.querySelector('input[type=\"password\"]');" +
        "if (pwd) { pwd.focus(); } })();";
    await _controller.runJavaScript(js);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已填入学号，请手动输入密码')),
      );
    }
  }

  Future<String?> _askStudentId() async {
    final controller = TextEditingController(
      text: ref.read(eduPrefsProvider).studentId,
    );
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('填写学号'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: '学号',
            hintText: '只保存在本机，不保存密码',
            border: OutlineInputBorder(),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  void _explainFlow() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('怎么导入'),
        content: const Text(
          '1. 在下面的网页里用学号密码登录教务系统（也可以微信扫码）。\n'
          '2. 登录后进入「信息查询 → 学生课表查询」，确认学年学期。\n'
          '3. 回到这里点「识别导课」，我们会在页面内读取课表。\n\n'
          '密码只在网页里输入，应用不保存、不上传。',
          style: TextStyle(height: 1.6, fontSize: 12),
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

  Future<void> _recognize() async {
    setState(() {
      _busy = true;
      _error = null;
      _hint = null;
    });
    try {
      final url = await _controller.currentUrl();
      if (url == null || !url.contains('xaiu.edu.cn')) {
        _fail('当前不在教务系统页面', '请先登录并打开课表页，再点「识别导课」');
        return;
      }
      final semester = ref.read(semesterProvider).valueOrNull;
      final semesterId = semester?.id ?? 'sem';
      final offset = ref.read(activeCoursesProvider).length;

      final fetched = await _request(
        _fetchJs(_term),
        timeout: const Duration(seconds: 25),
      );
      if (fetched == null || fetched.isEmpty) {
        _fail('识别超时', '页面可能还没加载完，稍后再点一次');
        return;
      }
      if (fetched.startsWith('ERR:')) {
        _fail('读取课表失败', fetched.substring(4));
        return;
      }

      var text = fetched;
      if (text.startsWith('"') && text.endsWith('"')) {
        try {
          text = jsonDecode(text) as String;
        } on FormatException {
          // 保持原样
        }
      }

      var result = _parseText(text, semesterId, offset);
      if (result.courses.isEmpty) {
        final pageHtml = await _request(
          'ImportBridge.postMessage(document.documentElement.outerHTML);',
          timeout: const Duration(seconds: 10),
        );
        if (pageHtml != null && pageHtml.isNotEmpty) {
          result = _parseText(pageHtml, semesterId, offset);
        }
      }

      if (result.courses.isEmpty) {
        _fail(
          '没有识别到课程',
          '请确认已登录，并停留在「学生课表查询」页面；也可以换一个学年学期再试',
        );
        return;
      }
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EduPreviewPage(
            courses: result.courses,
            skipped: result.skipped,
            term: _term,
            studentId: ref.read(eduPrefsProvider).studentId,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  TimetableParseResult _parseText(String text, String semesterId, int offset) {
    final trimmed = text.trim();
    if (trimmed.startsWith('{')) {
      final json = tryDecodeJson(trimmed);
      if (json != null) {
        final parsed = parseTimetable(
          json,
          semesterId: semesterId,
          colorOffset: offset,
        );
        if (parsed.courses.isNotEmpty) {
          return parsed;
        }
      }
    }
    return parseTimetableHtml(
      text,
      semesterId: semesterId,
      colorOffset: offset,
    );
  }

  Future<String?> _request(String js, {required Duration timeout}) {
    final completer = Completer<String>();
    _messageCompleter = completer;
    _controller.runJavaScript(js);
    return completer.future.timeout(timeout, onTimeout: () => '');
  }

  String _fetchJs(ZfTerm term) {
    final xnm = term.xnm.toString();
    final xqm = term.xqm.toString();
    final body = "'xnm=' + encodeURIComponent('" +
        xnm +
        "') + '&xqm=' + encodeURIComponent('" +
        xqm +
        "') + '&kzlx=ck'";
    return "(function(){ try { fetch('/kbcx/xskbcx_cxXsgrkb.html?gnmkdm=N2151', {" +
        "method: 'POST'," +
        "headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' }," +
        "body: " +
        body +
        "," +
        "credentials: 'include'" +
        "}).then(function(r){ return r.text(); })" +
        ".then(function(t){ ImportBridge.postMessage(t); })" +
        ".catch(function(e){ ImportBridge.postMessage('ERR:' + e); });" +
        "} catch (e) { ImportBridge.postMessage('ERR:' + e); } })();";
  }

  void _fail(String message, String hint) {
    setState(() {
      _error = message;
      _hint = hint;
      _busy = false;
    });
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 19, color: context.secondaryTextColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: context.secondaryTextColor),
            ),
          ],
        ),
      ),
    );
  }
}
