import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';
import 'package:xaiu_class/data/sources/zf/zf_crypto.dart';

Uint8List _bigIntToBytes(BigInt value) {
  final hex = value.toRadixString(16);
  final padded = hex.length.isOdd ? '0' + hex : hex;
  final bytes = Uint8List(padded.length ~/ 2);
  for (var index = 0; index < bytes.length; index++) {
    bytes[index] = int.parse(padded.substring(index * 2, index * 2 + 2), radix: 16);
  }
  return bytes;
}

void main() {
  test('RSA 加密结果可以用私钥解开', () {
    final random = FortunaRandom();
    random.seed(
      KeyParameter(
        Uint8List.fromList(List<int>.generate(32, (index) => index + 7)),
      ),
    );
    final generator = RSAKeyGenerator()
      ..init(ParametersWithRandom(
        RSAKeyGeneratorParameters(BigInt.from(65537), 1024, 64),
        random,
      ));
    final pair = generator.generateKeyPair();
    final publicKey = pair.publicKey as RSAPublicKey;
    final privateKey = pair.privateKey as RSAPrivateKey;

    const password = 'Xaiu#123456';
    final encrypted = zfEncryptPassword(
      password,
      base64.encode(_bigIntToBytes(publicKey.modulus!)),
      base64.encode(_bigIntToBytes(publicKey.publicExponent!)),
    );

    final decoder = PKCS1Encoding(RSAEngine())
      ..init(false, PrivateKeyParameter<RSAPrivateKey>(privateKey));
    final plain = decoder.process(base64.decode(encrypted));
    expect(utf8.decode(plain), password);
  });
}
