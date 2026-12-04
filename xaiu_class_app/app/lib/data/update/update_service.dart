import 'package:dio/dio.dart';

/// GitHub 上的一个发布版本。
class AppRelease {
  const AppRelease({
    required this.version,
    required this.tag,
    required this.notes,
    required this.pageUrl,
    this.downloadUrl,
  });

  final String version;
  final String tag;
  final String notes;
  final String pageUrl;
  final String? downloadUrl;
}

/// 通过 GitHub API 查询最新 Release。
///
/// 只读公开接口，不需要 Token；失败时静默返回 null，不打扰用户。
class UpdateService {
  UpdateService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.github.com',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 12),
                headers: <String, String>{
                  'Accept': 'application/vnd.github+json',
                  'User-Agent': 'xaiu-class-app',
                },
              ),
            );

  static const String repo = 'liangjie798/xaiu-class';

  final Dio _dio;

  Future<AppRelease?> latest() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/repos/' + repo + '/releases/latest',
      );
      final data = response.data;
      if (data == null) {
        return null;
      }
      final tag = (data['tag_name'] ?? '').toString();
      final version = tag.startsWith('v') ? tag.substring(1) : tag;
      final assets = (data['assets'] as List<dynamic>?) ?? const <dynamic>[];
      String? download;
      for (final item in assets) {
        if (item is Map && item['name'].toString().contains('arm64-v8a')) {
          download = item['browser_download_url']?.toString();
          break;
        }
      }
      if (download == null && assets.isNotEmpty) {
        final first = assets.first;
        if (first is Map) {
          download = first['browser_download_url']?.toString();
        }
      }
      return AppRelease(
        version: version,
        tag: tag,
        notes: (data['body'] ?? '').toString(),
        pageUrl: (data['html_url'] ?? '').toString(),
        downloadUrl: download,
      );
    } on DioException {
      return null;
    } catch (_) {
      return null;
    }
  }
}

/// 语义化版本比较：remote 是否比 current 新。
bool isNewerVersion(String remote, String current) {
  final remoteParts = remote.split('.').map((part) => int.tryParse(part) ?? 0).toList();
  final currentParts = current.split('.').map((part) => int.tryParse(part) ?? 0).toList();
  for (var index = 0; index < 3; index++) {
    final remoteValue = index < remoteParts.length ? remoteParts[index] : 0;
    final currentValue = index < currentParts.length ? currentParts[index] : 0;
    if (remoteValue != currentValue) {
      return remoteValue > currentValue;
    }
  }
  return false;
}
