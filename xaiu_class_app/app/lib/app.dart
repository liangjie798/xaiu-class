// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_page.dart';
import 'features/auth/service_unavailable_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/permission/permission_dialog.dart';
import 'features/shell/home_shell.dart';
import 'features/splash/splash_page.dart';
import 'providers/app_providers.dart';
import 'providers/auth_providers.dart';

class XaiuClassApp extends ConsumerWidget {
  const XaiuClassApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      title: '西外课表',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: const Locale('zh', 'CN'),
      supportedLocales: const <Locale>[Locale('zh', 'CN')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        // ignore: deprecated_member_use — 本地化委托仍需从 flutter_localizations 引入
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        // ignore: deprecated_member_use
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AppBoot(),
    );
  }
}

/// 冷启动先播启动动画，再进入登录闸门。
class AppBoot extends StatefulWidget {
  const AppBoot({super.key});

  @override
  State<AppBoot> createState() => _AppBootState();
}

class _AppBootState extends State<AppBoot> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      child: _ready
          ? const AuthGate()
          : SplashPage(onFinished: () => setState(() => _ready = true)),
    );
  }
}

/// 启动后强制登录：未登录只允许停留在登录页。
///
/// 例外：服务器地址尚未配置时给出提示页，允许继续本地使用，
/// 避免开发阶段把应用锁死。
class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  bool _localOnly = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (auth.isLoggedIn || _localOnly) {
      return const RootGate();
    }
    if (AppConfig.apiBaseUrl.isEmpty) {
      return ServiceUnavailablePage(
        onContinueLocal: () => setState(() => _localOnly = true),
      );
    }
    return const LoginPage();
  }
}

/// 首启引导与主界面之间的路由闸门。
class RootGate extends ConsumerStatefulWidget {
  const RootGate({super.key});

  @override
  ConsumerState<RootGate> createState() => _RootGateState();
}

class _RootGateState extends ConsumerState<RootGate> {
  bool _permissionDialogScheduled = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    ref.listen<AppSettings>(settingsProvider, (previous, next) {
      if (next.onboardingDone && !next.permissionAcknowledged) {
        _schedulePermissionDialog();
      }
    });
    if (settings.onboardingDone && !settings.permissionAcknowledged) {
      _schedulePermissionDialog();
    }
    if (!settings.onboardingDone) {
      return const OnboardingPage();
    }
    final semester = ref.watch(semesterProvider);
    return semester.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(child: Text('学期数据读取失败：$error')),
      ),
      data: (value) => value == null ? const OnboardingPage() : const HomeShell(),
    );
  }

  void _schedulePermissionDialog() {
    if (_permissionDialogScheduled) {
      return;
    }
    _permissionDialogScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      await showPermissionDialog(context);
      if (!mounted) {
        return;
      }
      await ref.read(settingsProvider.notifier).acknowledgePermissions();
    });
  }
}
