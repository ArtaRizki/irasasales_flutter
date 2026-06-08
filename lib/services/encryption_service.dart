import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart';

/// AES-128 CBC encryption service compatible with the Java AESUtil implementation.
///
/// The Java implementation uses:
/// - Algorithm: AES/CBC/PKCS5Padding (equivalent to PKCS7 for AES 16-byte blocks)
/// - Key: 128-bit (16 bytes) — passed as Base64-encoded string
/// - IV: 16 bytes randomly generated per encryption
/// - Output format: Base64(ciphertext) + "xxx" + Base64(key) + "yyy" + Base64(iv)
///
/// This service mirrors that behavior to ensure interoperability between
/// Flutter and server-side Java decryption.
class EncryptionService {
  static const int _keySize = 16; // AES-128

  /// Encrypts [plaintext] using AES-128 CBC with PKCS7 padding.
  ///
  /// The [key] parameter is a Base64-encoded 16-byte AES key.
  /// Returns the encrypted string in the format compatible with Java AESUtil:
  /// `Base64(ciphertext) + "xxx" + Base64(key) + "yyy" + Base64(iv)`
  ///
  /// Returns null if encryption fails.
  static String? encrypt(String plaintext, String key) {
    try {
      final keyBytes = _deriveKey(key);
      final ivBytes = _generateIV();

      final encrypter = Encrypter(AES(
        Key(Uint8List.fromList(keyBytes)),
        mode: AESMode.cbc,
        padding: 'PKCS7',
      ));

      final iv = IV(Uint8List.fromList(ivBytes));
      final encrypted = encrypter.encrypt(plaintext, iv: iv);

      final cipherBase64 = encrypted.base64;
      final keyBase64 = base64.encode(keyBytes);
      final ivBase64 = base64.encode(ivBytes);

      return '${cipherBase64}xxx${keyBase64}yyy$ivBase64';
    } catch (e) {
      return null;
    }
  }

  /// Decrypts [ciphertext] using AES-128 CBC with PKCS7 padding.
  ///
  /// The [key] parameter is a Base64-encoded 16-byte AES key.
  /// The [ciphertext] is expected in the format:
  /// `Base64(ciphertext) + "xxx" + Base64(key) + "yyy" + Base64(iv)`
  ///
  /// If the ciphertext contains embedded key/IV (the "xxx"/"yyy" format),
  /// those are used for decryption. Otherwise, the provided [key] is used
  /// with the IV extracted or derived.
  ///
  /// Returns null if decryption fails (corrupted data, mismatched keys, etc.)
  /// without crashing the application.
  static String? decrypt(String ciphertext, String key) {
    try {
      String cipherBase64;
      List<int> keyBytes;
      List<int> ivBytes;

      // Parse the combined format: ciphertext_base64 + "xxx" + key_base64 + "yyy" + iv_base64
      // Use lastIndexOf for "yyy" to handle cases where Base64 cipher contains "yyy",
      // then find "xxx" between cipher and key. The IV base64 is always 24 chars (16 bytes),
      // and the key base64 is always 24 chars (16 bytes).
      final yyyIndex = ciphertext.lastIndexOf('yyy');

      if (yyyIndex != -1) {
        final embeddedIv = ciphertext.substring(yyyIndex + 3);
        final beforeYyy = ciphertext.substring(0, yyyIndex);
        final xxxIndex = beforeYyy.lastIndexOf('xxx');

        if (xxxIndex != -1) {
          cipherBase64 = beforeYyy.substring(0, xxxIndex);
          final embeddedKey = beforeYyy.substring(xxxIndex + 3);

          keyBytes = base64.decode(embeddedKey);
          ivBytes = base64.decode(embeddedIv);
        } else {
          return null;
        }
      } else {
        // No embedded format found, cannot decrypt without IV
        return null;
      }

      final encrypter = Encrypter(AES(
        Key(Uint8List.fromList(keyBytes)),
        mode: AESMode.cbc,
        padding: 'PKCS7',
      ));

      final iv = IV(Uint8List.fromList(ivBytes));
      final decrypted = encrypter.decrypt64(cipherBase64, iv: iv);

      return decrypted;
    } catch (e) {
      return null;
    }
  }

  /// Derives a 16-byte AES key from the provided Base64-encoded key string.
  ///
  /// If the key is a valid Base64 string, it is decoded directly.
  /// If the decoded key is longer than 16 bytes, it is truncated.
  /// If shorter, it is padded with zeros to reach 16 bytes.
  /// This mirrors the Java SecretKeySpec behavior.
  static List<int> _deriveKey(String key) {
    try {
      final decoded = base64.decode(key);
      if (decoded.length == _keySize) {
        return decoded.toList();
      } else if (decoded.length > _keySize) {
        return decoded.sublist(0, _keySize).toList();
      } else {
        // Pad with zeros to reach key size
        final padded = List<int>.filled(_keySize, 0);
        for (int i = 0; i < decoded.length; i++) {
          padded[i] = decoded[i];
        }
        return padded;
      }
    } catch (e) {
      // If not valid Base64, use UTF-8 bytes padded/truncated to key size
      final bytes = utf8.encode(key);
      final padded = List<int>.filled(_keySize, 0);
      for (int i = 0; i < bytes.length && i < _keySize; i++) {
        padded[i] = bytes[i];
      }
      return padded;
    }
  }

  /// Generates a random 16-byte IV using a secure random number generator.
  /// Compatible with Java's `new SecureRandom().nextBytes(iv)`.
  static List<int> _generateIV() {
    final random = Random.secure();
    return List<int>.generate(_keySize, (_) => random.nextInt(256));
  }
}
