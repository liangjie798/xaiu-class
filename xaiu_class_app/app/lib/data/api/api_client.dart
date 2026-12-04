import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthUser {
  const AuthUser({required this.id, required this.email});

  final int id;
  final String email;
}

class LoginResult {
  const LoginResult({required this.token, required this.user});

  final String token;
  final AuthUser user;
}

/// 账号服务的薄客户端。
class ApiClient {
  ApiClient({required String baseUrl, Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: <String, String>{'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  Future<void> sendCode(String email) async {
    await _post('/api/auth/email/code', <String, Object>{'email': email});
  }

  Future<LoginResult> login(String email, String code) async {
    final data = await _post(
      '/api/auth/email/login',
      <String, Object>{'email': email, 'code': code},
    );
    final token = (data['token'] ?? '').toString();
    final user = data['user'];
    if (token.isEmpty || user is! Map) {
      throw const ApiException('登录响应异常');
    }
    return LoginResult(
      token: token,
      user: AuthUser(
        id: int.tryParse(user['id'].toString()) ?? 0,
        email: (user['email'] ?? '').toString(),
      ),
    );
  }

  Future<AuthUser> me(String token) async {
    final data = await _get('/api/me', token);
    final user = data['user'];
    if (user is! Map) {
      throw const ApiException('账号信息异常');
    }
    return AuthUser(
      id: int.tryParse(user['id'].toString()) ?? 0,
      email: (user['email'] ?? '').toString(),
    );
  }

  Future<void> deleteAccount(String token) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/api/me',
        options: Options(headers: <String, String>{'Authorization': 'Bearer ' + token}),
      );
    } on DioException catch (error) {
      throw ApiException(_messageOf(error));
    }
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, Object> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException(_messageOf(error));
    }
  }

  Future<Map<String, dynamic>> _get(String path, String token) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        options: Options(headers: <String, String>{'Authorization': 'Bearer ' + token}),
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException(_messageOf(error));
    }
  }

  String _messageOf(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return '连接服务器超时，请稍后再试';
    }
    if (error.type == DioExceptionType.connectionError) {
      return '连不上账号服务器，请检查网络';
    }
    return '请求失败，请稍后再试';
  }
}
