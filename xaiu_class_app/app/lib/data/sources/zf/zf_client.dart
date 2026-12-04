
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'zf_crypto.dart';
import 'zf_exception.dart';
import 'zf_http.dart';
import 'zf_parser.dart';

/// 正方 V9 教务客户端。
///
/// 只做三件事：密码登录、拉课表、把错误翻译成页面能看懂的提示。
/// 账号密码只在本次会话中使用，不落盘、不上传。
class ZfClient {
  ZfClient({Dio? dio, this.baseUrl = 'https://jwxt.xaiu.edu.cn'})
      : _dio = dio ?? _buildDio(baseUrl) {
    _dio.interceptors.add(CookieManager(_jar));
  }

  final String baseUrl;
  final Dio _dio;
  final CookieJar _jar = CookieJar();
  String? _studentId;

  static Dio _buildDio(String baseUrl) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 25),
        sendTimeout: const Duration(seconds: 15),
        followRedirects: false,
        responseType: ResponseType.plain,
        validateStatus: (status) => status != null && status < 500,
        headers: <String, String>{
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0 Mobile Safari/537.36',
          'Accept':
              'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        },
      ),
    );
    // 系统 DNS 失败时改走公共 DNS 解析，URL 与证书校验仍然针对原域名。
    dio.httpClientAdapter = ZfHttpAdapter();
    return dio;
  }

  bool get isLoggedIn => _studentId != null;

  /// 登录。成功返回，失败抛 [ZfException]。
  Future<void> login({
    required String studentId,
    required String password,
  }) async {
    try {
      final loginPage = await _dio.get<String>(
        '/xtgl/login_slogin.html',
      );
      _guardCas(loginPage);
      final html = loginPage.data ?? '';
      final token = extractCsrfToken(html);
      if (token == null) {
        throw const ZfException(
          ZfErrorKind.parse,
          '没有在登录页里找到校验参数，教务系统可能改版了',
        );
      }

      final keyResponse = await _dio.get<String>(
        '/xtgl/login_getPublicKey.html',
        queryParameters: <String, String>{
          'time': DateTime.now().millisecondsSinceEpoch.toString(),
        },
      );
      final keyJson = tryDecodeJson(keyResponse.data ?? '');
      final modulus = keyJson?['modulus']?.toString();
      final exponent = keyJson?['exponent']?.toString();
      if (modulus == null || exponent == null) {
        throw const ZfException(
          ZfErrorKind.parse,
          '没有拿到登录公钥，请稍后再试',
        );
      }

      final encrypted = zfEncryptPassword(password, modulus, exponent);
      final response = await _dio.post<String>(
        '/xtgl/login_slogin.html',
        data: <String, String>{
          'csrftoken': token,
          'yhm': studentId,
          'mm': encrypted,
          'language': 'zh_CN',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      _guardCas(response);
      final location = response.headers.value('location') ?? '';
      final body = response.data ?? '';
      if (location.contains('index_initMenu') ||
          location.contains('/xtgl/index') ||
          location.contains('/xtgl/index_initMenu')) {
        _studentId = studentId;
        return;
      }
      if (location.contains('ca.xaiu.edu.cn')) {
        throw const ZfException(
          ZfErrorKind.casRequired,
          '学校要求走统一身份认证，账号密码登录被拦截',
          detail: '下一步会加 CAS 登录流程；当前可先用「手动录入」',
        );
      }
      if (body.contains('kaptcha') || body.contains('验证码')) {
        throw const ZfException(
          ZfErrorKind.captcha,
          '教务系统要求输入验证码，当前版本暂不支持',
          detail: '请先在其他浏览器完成一次登录，或改用「手动录入」',
        );
      }
      if (location.contains('login_slogin') || body.contains('用户名或密码')) {
        throw const ZfException(ZfErrorKind.auth, '学号或密码不正确');
      }
      throw const ZfException(
        ZfErrorKind.auth,
        '登录没有通过，请检查学号密码或稍后再试',
      );
    } on ZfException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDio(error);
    }
  }

  /// 拉取指定学期的课表。
  Future<TimetableParseResult> fetchTimetable({
    required String semesterId,
    required String xnm,
    required String xqm,
    int colorOffset = 0,
  }) async {
    final studentId = _studentId;
    if (studentId == null) {
      throw const ZfException(ZfErrorKind.auth, '请先登录');
    }
    try {
      final response = await _dio.post<String>(
        '/kbcx/xskbcx_cxXsgrkb.html',
        queryParameters: <String, String>{
          'gnmkdm': 'N2151',
          'su': studentId,
        },
        data: <String, String>{'xnm': xnm, 'xqm': xqm, 'kzlx': 'ck'},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final body = response.data ?? '';
      if (looksLikeLoginPage(body)) {
        throw const ZfException(ZfErrorKind.auth, '登录已过期，请重新登录');
      }
      final json = tryDecodeJson(body);
      if (json == null) {
        throw const ZfException(
          ZfErrorKind.parse,
          '课表返回格式无法识别，可能教务系统改版了',
        );
      }
      final result = parseTimetable(
        json,
        semesterId: semesterId,
        colorOffset: colorOffset,
      );
      if (result.courses.isEmpty) {
        throw const ZfException(
          ZfErrorKind.parse,
          '这个学期没有读到课程，可能学期参数选错了',
        );
      }
      return result;
    } on ZfException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDio(error);
    }
  }

  Future<void> logout() async {
    _studentId = null;
    await _jar.deleteAll();
  }

  void _guardCas(Response<String> response) {
    final location = response.headers.value('location') ?? '';
    final body = response.data ?? '';
    if (location.contains('ca.xaiu.edu.cn') ||
        location.contains('/cas/login') ||
        body.contains('统一身份认证登录') ||
        body.contains('cas.xaiu.edu.cn')) {
      throw const ZfException(
        ZfErrorKind.casRequired,
        '学校启用了统一身份认证，当前版本还无法直接登录',
        detail: '可以先在浏览器登录一次，或使用手动录入',
      );
    }
  }

  ZfException _mapDio(DioException error) {
    final message = error.message ?? '';
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ZfException(ZfErrorKind.network, '连接教务系统超时，请检查网络');
    }
    if (error.type == DioExceptionType.connectionError) {
      if (message.contains('host lookup')) {
        return const ZfException(
          ZfErrorKind.network,
          '域名解析失败，已尝试公共 DNS 兜底仍不通',
          detail: '请检查手机「私人 DNS / 安全 DNS」设置，'
              '或确认校园网已完成认证；也可以先用浏览器打开一次教务系统',
        );
      }
      return ZfException(
        ZfErrorKind.network,
        '连不上教务系统，可能需要校园网',
        detail: message,
      );
    }
    return ZfException(
      ZfErrorKind.unknown,
      '登录过程中出现异常，请稍后再试',
      detail: message,
    );
  }
}
