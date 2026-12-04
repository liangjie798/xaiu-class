import 'dart:io';

import 'package:dio/io.dart';

import 'dns_resolver.dart';

/// 给 Dio 装上「先走公共 DNS 解析」的连接工厂。
///
/// 只替换建连用的 IP，URL / Host / SNI / 证书校验仍然是原域名，
/// 因此不会降低 HTTPS 的安全要求。
class ZfHttpAdapter extends IOHttpClientAdapter {
  ZfHttpAdapter() {
    createHttpClient = () {
      final client = HttpClient();
      client.connectionFactory = _connectionFactory;
      client.userAgent = null;
      return client;
    };
  }

  static Future<ConnectionTask<Socket>> _connectionFactory(
    Uri uri,
    String? proxyHost,
    int? proxyPort,
  ) async {
    if (proxyHost != null && proxyPort != null) {
      return Socket.startConnect(proxyHost, proxyPort);
    }
    try {
      // 正常网络：交给系统解析，零额外延迟
      return await Socket.startConnect(uri.host, uri.port);
    } on SocketException {
      // 解析失败（Failed host lookup）时才走公共 DNS 兜底
      final address = await UdpDnsResolver.instance.lookup(uri.host);
      if (address == null) {
        rethrow;
      }
      return Socket.startConnect(address, uri.port);
    }
  }
}
