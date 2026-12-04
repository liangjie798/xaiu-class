import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:xaiu_class/data/sources/zf/dns_resolver.dart';

Uint8List _encodeName(String name) {
  final builder = <int>[];
  for (final label in name.split('.')) {
    builder.add(label.length);
    builder.addAll(label.codeUnits);
  }
  builder.add(0);
  return Uint8List.fromList(builder);
}

Uint8List _response({required String answer, required bool ipv6}) {
  final builder = BytesBuilder();
  builder.add(<int>[0x12, 0x34, 0x81, 0x80]);
  builder.add(<int>[0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00]);
  builder.add(_encodeName('jwxt.xaiu.edu.cn'));
  builder.add(<int>[0x00, 1, 0x00, 1]);
  builder.add(<int>[0xC0, 0x0C]);
  builder.add(<int>[0x00, ipv6 ? 28 : 1, 0x00, 0x01]);
  builder.add(<int>[0x00, 0x00, 0x00, 0x3C]);
  if (ipv6) {
    builder.add(<int>[0x00, 16]);
    for (final group in answer.split(':')) {
      final value = int.parse(group, radix: 16);
      builder.add(<int>[(value >> 8) & 0xFF, value & 0xFF]);
    }
  } else {
    builder.add(<int>[0x00, 4]);
    for (final part in answer.split('.')) {
      builder.add(<int>[int.parse(part)]);
    }
  }
  return builder.toBytes();
}

void main() {
  test('构造 DNS 查询报文', () {
    final packet = buildDnsQuery(0x1234, 'jwxt.xaiu.edu.cn');
    expect(packet[0], 0x12);
    expect(packet[1], 0x34);
    expect(packet[2], 0x01);
    expect(packet[5], 0x01);
    expect(packet[12], 4);
    expect(packet[13], 'j'.codeUnitAt(0));
  });

  test('解析 A 记录', () {
    final data = _response(answer: '61.185.201.11', ipv6: false);
    expect(parseDnsAddress(data, 1), '61.185.201.11');
  });

  test('解析 AAAA 记录', () {
    final data = _response(answer: '2001:da8:4014:c:0:0:112:215', ipv6: true);
    expect(parseDnsAddress(data, 28), '2001:da8:4014:c:0:0:112:215');
  });

  test('无应答记录返回 null', () {
    final data = Uint8List.fromList(<int>[
      0x12, 0x34, 0x81, 0x80,
      0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    ]);
    expect(parseDnsAddress(data, 1), isNull);
  });

  test('报文过短返回 null', () {
    expect(parseDnsAddress(Uint8List.fromList(<int>[1, 2, 3]), 1), isNull);
  });
}
