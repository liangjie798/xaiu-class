// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/auth/login_page.dart';
import 'features/permission/permission_dialog.dart';
import 'features/splash/splash_page.dart';
import 'features/shell/home_shell.dart';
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

/// 冷启动先播启动动画，再进入路由闸门。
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

/// 启动后先判断是否登录：未登录且没跳过时停在登录页。
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final skipped = ref.watch(authPromptSkippedProvider);
    if (!auth.isLoggedIn && !skipped) {
      return const LoginPage(showSkip: true);
    }
    return const RootGate();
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
