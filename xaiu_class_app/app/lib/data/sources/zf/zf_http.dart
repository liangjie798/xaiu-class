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
    String? address;
    try {
      address = await UdpDnsResolver.instance.lookup(uri.host);
    } catch (_) {
      address = null;
    }
    final target = address ?? uri.host;
    return Socket.startConnect(target, uri.port);
  }
}
