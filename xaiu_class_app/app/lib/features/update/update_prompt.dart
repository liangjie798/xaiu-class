import 'dart:io';

import 'package:dio/dio.dart';
// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../data/update/update_service.dart';

/// 检查并提示更新。
///
/// [manual] 为 true 时，无论有没有新版本都会给反馈；自动检查则完全静默。
Future<void> checkForUpdate(
  BuildContext context,
  WidgetRef ref, {
  bool manual = false,
}) async {
  final info = await PackageInfo.fromPlatform();
  final release = await UpdateService().latest();
  if (!context.mounted) {
    return;
  }
  if (release == null) {
    if (manual) {
      _toast(context, '检查更新失败，请检查网络后再试');
    }
    return;
  }
  if (!isNewerVersion(release.version, info.version)) {
    if (manual) {
      _toast(context, '已是最新版本 ' + info.version);
    }
    return;
  }
  final chosen = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppPalette.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.system_update, size: 18, color: AppPalette.primaryDeep),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('发现新版本 ' + release.version)),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 260),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '当前版本 ' + info.version,
                style: TextStyle(fontSize: 11, color: context.faintTextColor),
              ),
              const SizedBox(height: 10),
              Text(
                _cleanNotes(release.notes),
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: context.primaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('稍后'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('立即更新'),
        ),
      ],
    ),
  );
  if (chosen != true || !context.mounted) {
    return;
  }
  await _downloadAndInstall(context, release);
}

String _cleanNotes(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return '修复问题并优化体验。';
  }
  if (trimmed.length <= 320) {
    return trimmed;
  }
  return trimmed.substring(0, 320) + '…';
}

Future<void> _downloadAndInstall(
  BuildContext context,
  AppRelease release,
) async {
  final url = release.downloadUrl;
  if (url == null) {
    _toast(context, '这个版本没有可下载的安装包，请到发布页手动下载');
    return;
  }
  final progress = ValueNotifier<double>(0);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text('正在下载更新'),
      content: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (context, value, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LinearProgressIndicator(value: value <= 0 ? null : value),
            const SizedBox(height: 10),
            Text(
              value <= 0 ? '准备中…' : (value * 100).toStringAsFixed(0) + '%',
              style: TextStyle(fontSize: 11, color: context.faintTextColor),
            ),
          ],
        ),
      ),
    ),
  );

  try {
    final directory = await getTemporaryDirectory();
    final file = File(
      directory.path + '/xaiu-class-' + release.version + '.apk',
    );
    await Dio().download(
      url,
      file.path,
      onReceiveProgress: (received, total) {
        if (total > 0) {
          progress.value = received / total;
        }
      },
    );
    if (!context.mounted) {
      return;
    }
    Navigator.of(context, rootNavigator: true).pop();
    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done && context.mounted) {
      _toast(context, '已下载，但打开安装器失败：' + result.message);
    }
  } on DioException {
    if (!context.mounted) {
      return;
    }
    Navigator.of(context, rootNavigator: true).pop();
    _toast(context, '下载失败，请到发布页手动下载：' + release.pageUrl);
  } finally {
    progress.dispose();
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
