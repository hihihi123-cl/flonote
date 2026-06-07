import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class SecureStorageService {
  static const String _encryptionKeyKey = 'flonote_encryption_key';
  
  final FlutterSecureStorage _secureStorage;
  
  SecureStorageService() : _secureStorage = const FlutterSecureStorage();
  
  Future<List<int>> getOrCreateEncryptionKey() async {
    String? existingKey = await _secureStorage.read(key: _encryptionKeyKey);
    
    if (existingKey != null) {
      return base64Decode(existingKey);
    } else {
      final key = _generateSecureKey();
      await _secureStorage.write(
        key: _encryptionKeyKey,
        value: base64Encode(key),
      );
      return key;
    }
  }
  
  List<int> _generateSecureKey() {
    final random = Random.secure();
    return List<int>.generate(32, (_) => random.nextInt(256));
  }
  
  Future<void> deleteAllKeys() async {
    await _secureStorage.delete(key: _encryptionKeyKey);
  }
  
  Future<bool> hasKeys() async {
    final key = await _secureStorage.read(key: _encryptionKeyKey);
    return key != null;
  }
  
  String generateHmacSignature(String data, List<int> key) {
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(utf8.encode(data));
    return digest.toString();
  }
}