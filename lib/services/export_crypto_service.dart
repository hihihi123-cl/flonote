import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';

class ExportCryptoService {
  static const int formatVersionDevice = 2;
  static const int formatVersionPassword = 3;
  static const String legacyExportSecret = 'flonote_export_key';
  static const int minPasswordLength = 6;

  static List<int> generateSalt() {
    final random = Random.secure();
    return List.generate(16, (_) => random.nextInt(256));
  }

  static List<int> deriveKeyFromPassword(String password, List<int> salt) {
    var block = sha256.convert([...utf8.encode(password), ...salt]).bytes;
    for (var i = 0; i < 120000; i++) {
      block = sha256.convert([...block, ...salt, i % 256]).bytes;
    }
    return block;
  }

  static String signPayload(String payloadJson, List<int> key) {
    final hmac = Hmac(sha256, key);
    return hmac.convert(utf8.encode(payloadJson)).toString();
  }

  static bool verifySignature(String payloadJson, String signature, List<int> key) {
    return signPayload(payloadJson, key) == signature;
  }

  static bool verifyLegacySignature(String payloadJson, String signature) {
    final hmac = Hmac(sha256, utf8.encode(legacyExportSecret));
    return hmac.convert(utf8.encode(payloadJson)).toString() == signature;
  }

  static String buildPasswordProtectedJson({
    required Map<String, dynamic> exportData,
    required String password,
  }) {
    if (password.length < minPasswordLength) {
      throw Exception('Backup password too short');
    }

    final salt = generateSalt();
    final key = deriveKeyFromPassword(password, salt);
    final payloadJson = jsonEncode(exportData);
    final signature = signPayload(payloadJson, key);
    final envelope = jsonEncode({
      'data': exportData,
      'signature': signature,
    });
    final encrypted = encryptEnvelope(envelope, key);

    return jsonEncode({
      'format': formatVersionPassword,
      'salt': base64Encode(salt),
      'encrypted': encrypted,
    });
  }

  static Map<String, dynamic> decryptPayload({
    required Map<String, dynamic> outer,
    required List<int> key,
  }) {
    final encrypted = outer['encrypted'] as String?;
    if (encrypted == null) {
      throw Exception('Invalid backup format');
    }

    final envelopeJson = decryptEnvelope(encrypted, key);
    final envelope = jsonDecode(envelopeJson) as Map<String, dynamic>;
    final payload = envelope['data'];
    final signature = envelope['signature'] as String?;
    if (payload == null || signature == null) {
      throw Exception('Invalid backup format');
    }

    final payloadJson = jsonEncode(payload);
    if (!verifySignature(payloadJson, signature, key)) {
      throw Exception('Invalid backup signature');
    }

    return Map<String, dynamic>.from(payload as Map);
  }

  static Map<String, dynamic> parseOuterJson(String jsonString) {
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  static int? peekFormat(String jsonString) {
    try {
      final outer = parseOuterJson(jsonString);
      final format = outer['format'];
      if (format is int) return format;
      if (outer.containsKey('data')) return 1;
      return null;
    } catch (_) {
      return null;
    }
  }

  static String encryptEnvelope(String envelopeJson, List<int> key) {
    final cipher = HiveAesCipher(key);
    final input = Uint8List.fromList(utf8.encode(envelopeJson));
    final output = Uint8List(cipher.maxEncryptedSize(input));
    final length = cipher.encrypt(input, 0, input.length, output, 0);
    return base64Encode(output.sublist(0, length));
  }

  static String decryptEnvelope(String encryptedBase64, List<int> key) {
    final cipher = HiveAesCipher(key);
    final input = Uint8List.fromList(base64Decode(encryptedBase64));
    final output = Uint8List(input.length);
    final length = cipher.decrypt(input, 0, input.length, output, 0);
    return utf8.decode(output.sublist(0, length));
  }
}
