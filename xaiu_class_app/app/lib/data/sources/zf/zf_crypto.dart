import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// 用正方下发的公钥加密密码：RSA / PKCS#1 v1.5，输出 Base64。
String zfEncryptPassword(
  String password,
  String modulusBase64,
  String exponentBase64,
) {
  final key = RSAPublicKey(
    _parseBigInt(modulusBase64),
    _parseBigInt(exponentBase64),
  );
  final engine = PKCS1Encoding(RSAEngine())
    ..init(true, PublicKeyParameter<RSAPublicKey>(key));
  final input = Uint8List.fromList(utf8.encode(password));
  return base64.encode(engine.process(input));
}

/// 有的学校返回十六进制字符串，有的返回 Base64，这里做一次启发式判断。
BigInt _parseBigInt(String raw) {
  final text = raw.replaceAll(RegExp(r'\s'), '').trim();
  if (text.isEmpty) {
    throw const FormatException('公钥参数为空');
  }
  final looksHex = RegExp(r'^[0-9a-fA-F]+$').hasMatch(text);
  if (looksHex && text.length.isEven) {
    return BigInt.parse(text, radix: 16);
  }
  final bytes = base64.decode(base64.normalize(text));
  final buffer = StringBuffer();
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return BigInt.parse(buffer.toString(), radix: 16);
}
