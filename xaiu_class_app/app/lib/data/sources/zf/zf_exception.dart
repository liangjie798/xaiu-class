/// 教务接入的错误类型，页面据此给出可操作提示。
enum ZfErrorKind {
  network,
  auth,
  captcha,
  casRequired,
  server,
  parse,
  unknown,
}

class ZfException implements Exception {
  const ZfException(this.kind, this.message, {this.detail});

  final ZfErrorKind kind;
  final String message;
  final String? detail;

  @override
  String toString() => message;
}
