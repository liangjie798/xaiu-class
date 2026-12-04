import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../data/api/api_client.dart';
import 'infrastructure_providers.dart';

class AuthState {
  const AuthState({this.token, this.email});

  final String? token;
  final String? email;

  bool get isLoggedIn => token != null && token!.isNotEmpty;
}

class AuthNotifier extends Notifier<AuthState> {
  static const String _tokenKey = 'auth.token';
  static const String _emailKey = 'auth.email';

  SharedPreferences get _preferences => ref.read(sharedPreferencesProvider);

  @override
  AuthState build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    final token = preferences.getString(_tokenKey);
    final email = preferences.getString(_emailKey);
    return AuthState(
      token: (token == null || token.isEmpty) ? null : token,
      email: email,
    );
  }

  ApiClient client() {
    if (AppConfig.apiBaseUrl.isEmpty) {
      throw const ApiException('账号服务尚未配置，请先在 AppConfig.apiBaseUrl 填写服务器地址');
    }
    return ApiClient(baseUrl: AppConfig.apiBaseUrl);
  }

  Future<void> save(LoginResult result) async {
    await _preferences.setString(_tokenKey, result.token);
    await _preferences.setString(_emailKey, result.user.email);
    state = AuthState(token: result.token, email: result.user.email);
  }

  Future<void> logout() async {
    await _preferences.remove(_tokenKey);
    await _preferences.remove(_emailKey);
    state = const AuthState();
  }
}

final NotifierProvider<AuthNotifier, AuthState> authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

/// 用户选择「先不登录」时记住，避免每次启动都挡在登录页。
class AuthPromptNotifier extends Notifier<bool> {
  static const String _key = 'auth.prompt_skipped';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> skip() async {
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
    state = true;
  }

  Future<void> reset() async {
    await ref.read(sharedPreferencesProvider).remove(_key);
    state = false;
  }
}

final NotifierProvider<AuthPromptNotifier, bool> authPromptSkippedProvider =
    NotifierProvider<AuthPromptNotifier, bool>(AuthPromptNotifier.new);
