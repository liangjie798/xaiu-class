// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../core/widgets/app_background.dart';

/// 账号服务还没部署时的兜底页：避免「强制登录」把应用直接锁死。
class ServiceUnavailablePage extends StatelessWidget {
  const ServiceUnavailablePage({super.key, required this.onContinueLocal});

  final VoidCallback onContinueLocal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppPalette.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.cloud_off_outlined,
                    size: 26,
                    color: AppPalette.primaryDeep,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '账号服务尚未部署',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: context.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '开发者在 AppConfig.apiBaseUrl 里还没有填写服务器地址，'
                  '所以暂时无法登录。你可以先用本地模式，课表只保存在这台设备上。',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.7,
                    color: context.secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onContinueLocal,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('继续本地使用'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
