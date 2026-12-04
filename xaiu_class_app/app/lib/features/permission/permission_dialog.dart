// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';

/// 首次启动的「权限与数据说明」。
///
/// 说明：网络权限属于安装时自动授予的普通权限，系统不会弹运行期对话框；
/// 这里做的是透明告知，并把后续版本会申请的权限提前讲清楚。
Future<void> showPermissionDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text('权限与数据说明'),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Item(
              icon: Icons.wifi,
              title: '网络权限（已随安装授予）',
              desc: '用于登录教务、拉取课表。系统不会弹出运行期授权框，'
                  '如果导入失败，请到「设置 → 应用 → 西外课表」确认网络未被限制。',
            ),
            SizedBox(height: 14),
            _Item(
              icon: Icons.notifications_none,
              title: '通知（后续版本才会申请）',
              desc: '等上课提醒做好后，会单独向你申请，拒绝不影响课表使用。',
            ),
            SizedBox(height: 14),
            _Item(
              icon: Icons.lock_outline,
              title: '我们不收集什么',
              desc: '通讯录、位置、相册、剪贴板内容都不会读取；账号密码只在登录时使用，'
                  '不保存、不上传。',
            ),
          ],
        ),
      ),
      actions: <Widget>[
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('我知道了'),
        ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.title, required this.desc});

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: context.primaryTintColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: AppPalette.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.primaryTextColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: context.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
