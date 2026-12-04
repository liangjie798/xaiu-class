import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// 直接用 UDP 向公共 DNS 查询 A 记录。
///
/// 为什么不用系统解析：校园网或「私人 DNS」配置异常时，系统解析会直接失败
/// （应用里表现为 Failed host lookup），但向 223.5.5.5 这类公共 DNS 发 UDP
/// 往往仍然可用。这里不依赖任何第三方包，自己拼 DNS 报文。
class UdpDnsResolver {
  UdpDnsResolver._();

  static final UdpDnsResolver instance = UdpDnsResolver._();

  static const List<String> _servers = <String>[
    '223.5.5.5', // 阿里
    '119.29.29.29', // 腾讯
    '114.114.114.114',
  ];

  final Map<String, String> _cache = <String, String>{};
  final Random _random = Random();

  /// 返回一个可用 IP，失败返回 null。
  Future<String?> lookup(String host) async {
    final cached = _cache[host];
    if (cached != null) {
      return cached;
    }
    if (host.isEmpty) {
      return null;
    }
    for (final server in _servers) {
      final address = await _queryAddress(server, host, 1);
      if (address != null) {
        _cache[host] = address;
        return address;
      }
    }
    // IPv4 全部失败时，再试一次 IPv6
    for (final server in _servers.take(2)) {
      final address = await _queryAddress(server, host, 28);
      if (address != null) {
        _cache[host] = address;
        return address;
      }
    }
    return null;
  }

  Future<String?> _queryAddress(String server, String host, int qtype) async {
    RawDatagramSocket? socket;
    StreamSubscription<RawSocketEvent>? subscription;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      final id = _random.nextInt(65536);
      final packet = buildDnsQuery(id, host, qtype: qtype);
      socket.send(packet, InternetAddress(server), 53);

      final completer = Completer<Uint8List?>();
      subscription = socket.listen((event) {
        if (event != RawSocketEvent.read) {
          return;
        }
        final datagram = socket!.receive();
        if (datagram == null || datagram.data.length < 12) {
          return;
        }
        final data = datagram.data;
        final responseId = (data[0] << 8) | data[1];
        if (responseId == id && !completer.isCompleted) {
          completer.complete(data);
        }
      });

      final response = await completer.future.timeout(
        const Duration(milliseconds: 1500),
        onTimeout: () => null,
      );
      if (response == null) {
        return null;
      }
      return parseDnsAddress(response, qtype);
    } catch (_) {
      return null;
    } finally {
      await subscription?.cancel();
      socket?.close();
    }
  }
}

/// 手工构造一个 DNS 查询报文。
Uint8List buildDnsQuery(int id, String host, {int qtype = 1}) {
  final builder = BytesBuilder();
  builder.addByte((id >> 8) & 0xFF);
  builder.addByte(id & 0xFF);
  builder.add(<int>[0x01, 0x00]); // 标准查询，期望递归
  builder.add(<int>[0x00, 0x01]); // QDCOUNT
  builder.add(<int>[0x00, 0x00]); // ANCOUNT
  builder.add(<int>[0x00, 0x00]); // NSCOUNT
  builder.add(<int>[0x00, 0x00]); // ARCOUNT
  for (final label in host.split('.')) {
    if (label.isEmpty) {
      continue;
    }
    final bytes = label.codeUnits;
    if (bytes.length > 63) {
      throw ArgumentError('域名标签过长');
    }
    builder.addByte(bytes.length);
    builder.add(bytes);
  }
  builder.addByte(0); // 根
  builder.addByte((qtype >> 8) & 0xFF);
  builder.addByte(qtype & 0xFF);
  builder.add(<int>[0x00, 0x01]); // IN
  return builder.toBytes();
}

/// 从响应报文里取第一条 A / AAAA 记录，失败返回 null。
String? parseDnsAddress(Uint8List data, int qtype) {
  if (data.length < 12) {
    return null;
  }
  final answerCount = (data[6] << 8) | data[7];
  if (answerCount == 0) {
    return null;
  }
  var offset = 12;
  final questionCount = (data[4] << 8) | data[5];
  for (var index = 0; index < questionCount; index++) {
    offset = _skipName(data, offset);
    offset += 4;
    if (offset > data.length) {
      return null;
    }
  }
  for (var index = 0; index < answerCount; index++) {
    offset = _skipName(data, offset);
    if (offset + 10 > data.length) {
      return null;
    }
    final type = (data[offset] << 8) | data[offset + 1];
    final length = (data[offset + 8] << 8) | data[offset + 9];
    final start = offset + 10;
    if (start + length > data.length) {
      return null;
    }
    if (type == qtype) {
      if (type == 1 && length == 4) {
        return <String>[
          data[start].toString(),
          data[start + 1].toString(),
          data[start + 2].toString(),
          data[start + 3].toString(),
        ].join('.');
      }
      if (type == 28 && length == 16) {
        final parts = <String>[];
        for (var group = 0; group < 8; group++) {
          final value = (data[start + group * 2] << 8) | data[start + group * 2 + 1];
          parts.add(value.toRadixString(16));
        }
        return parts.join(':');
      }
    }
    offset = start + length;
  }
  return null;
}

int _skipName(Uint8List data, int offset) {
  while (offset < data.length) {
    final length = data[offset];
    if (length == 0) {
      return offset + 1;
    }
    if (length & 0xC0 == 0xC0) {
      return offset + 2;
    }
    offset += 1 + length;
  }
  return data.length;
}
