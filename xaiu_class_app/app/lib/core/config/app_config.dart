/// 全局配置。
abstract final class AppConfig {
  /// 更新清单地址。填了就走自己的 OSS（推荐），留空则回退到 GitHub API。
  ///
  /// 清单格式：
  /// {
  ///   "version": "0.6.0",
  ///   "notes": "更新说明",
  ///   "url": "https://xxx.oss-cn-xxx.aliyuncs.com/xaiu-class-0.6.0-arm64-v8a.apk",
  ///   "page_url": "https://example.com/download"
  /// }
  static const String updateManifestUrl = '';

  /// 账号服务地址（部署后填，例如 https://api.example.com）。
  /// 留空时登录页会提示「服务未配置」。
  static const String apiBaseUrl = 'https://lht574.cn';

  /// 应用名（收费版去校名化时改这里）。
  static const String appName = '西外课表';
}
