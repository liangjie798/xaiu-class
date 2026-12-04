import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infrastructure_providers.dart';

enum AppThemeMode { system, light, dark }

enum AppTemplateMode { auto, winter, summer }

class AppSettings {
  const AppSettings({
    this.onboardingDone = false,
    this.permissionAcknowledged = false,
    this.themeMode = AppThemeMode.system,
    this.templateMode = AppTemplateMode.auto,
  });

  final bool onboardingDone;

  /// 是否已经看过「权限与数据说明」。
  final bool permissionAcknowledged;
  final AppThemeMode themeMode;
  final AppTemplateMode templateMode;

  AppSettings copyWith({
    bool? onboardingDone,
    bool? permissionAcknowledged,
    AppThemeMode? themeMode,
    AppTemplateMode? templateMode,
  }) {
    return AppSettings(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      permissionAcknowledged:
          permissionAcknowledged ?? this.permissionAcknowledged,
      themeMode: themeMode ?? this.themeMode,
      templateMode: templateMode ?? this.templateMode,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const String _onboardingKey = 'settings.onboarding_done';
  static const String _permissionKey = 'settings.permission_ack';
  static const String _themeKey = 'settings.theme_mode';
  static const String _templateKey = 'settings.template_mode';

  SharedPreferences get _preferences => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      onboardingDone: preferences.getBool(_onboardingKey) ?? false,
      permissionAcknowledged: preferences.getBool(_permissionKey) ?? false,
      themeMode: _readTheme(preferences.getString(_themeKey)),
      templateMode: _readTemplate(preferences.getString(_templateKey)),
    );
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingDone: true);
    await _preferences.setBool(_onboardingKey, true);
  }

  Future<void> acknowledgePermissions() async {
    state = state.copyWith(permissionAcknowledged: true);
    await _preferences.setBool(_permissionKey, true);
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _preferences.setString(_themeKey, mode.name);
  }

  Future<void> setTemplateMode(AppTemplateMode mode) async {
    state = state.copyWith(templateMode: mode);
    await _preferences.setString(_templateKey, mode.name);
  }

  Future<void> resetOnboarding() async {
    state = state.copyWith(onboardingDone: false);
    await _preferences.setBool(_onboardingKey, false);
  }

  AppThemeMode _readTheme(String? raw) {
    for (final value in AppThemeMode.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return AppThemeMode.system;
  }

  AppTemplateMode _readTemplate(String? raw) {
    for (final value in AppTemplateMode.values) {
      if (value.name == raw) {
        return value;
      }
    }
    return AppTemplateMode.auto;
  }
}

final NotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
