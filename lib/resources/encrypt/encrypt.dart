import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionHelper {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static Future<String> generateAndStoreKey() async {
    const String passphrase = "cdtiarchaeology123456789"; // Strong passphrase
    Uint8List keyBytes = Uint8List.fromList(sha256.convert(utf8.encode(passphrase)).bytes);
    String keyBase64 = base64Encode(keyBytes);
    await _secureStorage.write(key: 'aes_key', value: keyBase64);
    return keyBase64;
  }
  static Future<String> generateAndStoreIV() async {
    final iv = encrypt.IV.fromLength(16); // 16-byte IV
    String ivBase64 = base64Encode(iv.bytes);
    await _secureStorage.write(key: 'aes_iv', value: ivBase64);
    return ivBase64;
  }

  /// Retrieves AES key from storage (generates if missing)
  static Future<String> getKey() async {
    String? key = await _secureStorage.read(key: 'aes_key');
    return key ?? await generateAndStoreKey();
  }

  /// Retrieves IV from storage (generates if missing)
  static Future<String> getIV() async {
    String? iv = await _secureStorage.read(key: 'aes_iv');
    return iv ?? await generateAndStoreIV();
  }

  /// Encrypts the given data using AES encryption
  static String encryptData(Map<String, dynamic> data, String keyBase64, String ivBase64) {
    final key = encrypt.Key.fromBase64(keyBase64);
    final iv = encrypt.IV.fromBase64(ivBase64);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));

    String jsonData = jsonEncode(data);
    final encrypted = encrypter.encrypt(jsonData, iv: iv);
    return encrypted.base64;
  }

  /// Decrypts the given encrypted data
  static String decryptData(String encryptedData, String keyBase64, String ivBase64) {
    final key = encrypt.Key.fromBase64(keyBase64);
    final iv = encrypt.IV.fromBase64(ivBase64);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));

    final decrypted = encrypter.decrypt(encrypt.Encrypted.fromBase64(encryptedData), iv: iv);
    return decrypted;
  }
}
