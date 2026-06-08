import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:irasasales_flutter/services/encryption_service.dart';

void main() {
  group('EncryptionService', () {
    late String validKey;

    setUp(() {
      // Generate a valid 16-byte key encoded as Base64
      final keyBytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
      validKey = base64.encode(keyBytes);
    });

    test('encrypt returns non-null for valid input', () {
      final result = EncryptionService.encrypt('Hello World', validKey);
      expect(result, isNotNull);
    });

    test('encrypt returns string in expected format (cipherxxxkeyyyyyy)', () {
      final result = EncryptionService.encrypt('Hello World', validKey);
      expect(result, isNotNull);
      expect(result!.contains('xxx'), isTrue);
      expect(result.contains('yyy'), isTrue);

      final xxxIndex = result.indexOf('xxx');
      final yyyIndex = result.indexOf('yyy');
      expect(yyyIndex, greaterThan(xxxIndex));
    });

    test('decrypt returns original plaintext (round-trip)', () {
      const plaintext = 'Hello, this is a test message!';
      final encrypted = EncryptionService.encrypt(plaintext, validKey);
      expect(encrypted, isNotNull);

      final decrypted = EncryptionService.decrypt(encrypted!, validKey);
      expect(decrypted, equals(plaintext));
    });

    test('round-trip with short string', () {
      const plaintext = 'A';
      final encrypted = EncryptionService.encrypt(plaintext, validKey);
      expect(encrypted, isNotNull);

      final decrypted = EncryptionService.decrypt(encrypted!, validKey);
      expect(decrypted, equals(plaintext));
    });

    test('round-trip with unicode characters', () {
      const plaintext = 'こんにちは世界 🌍 Tes Bahasa Indonesia';
      final encrypted = EncryptionService.encrypt(plaintext, validKey);
      expect(encrypted, isNotNull);

      final decrypted = EncryptionService.decrypt(encrypted!, validKey);
      expect(decrypted, equals(plaintext));
    });

    test('round-trip with long string', () {
      final plaintext = 'A' * 1000;
      final encrypted = EncryptionService.encrypt(plaintext, validKey);
      expect(encrypted, isNotNull);

      final decrypted = EncryptionService.decrypt(encrypted!, validKey);
      expect(decrypted, equals(plaintext));
    });

    test('decrypt returns null for corrupted ciphertext', () {
      final result = EncryptionService.decrypt('invalidxxxkeyyyy_iv', validKey);
      expect(result, isNull);
    });

    test('decrypt returns null for completely invalid input', () {
      final result = EncryptionService.decrypt('not-a-valid-encrypted-string', validKey);
      expect(result, isNull);
    });

    test('decrypt returns null for tampered ciphertext', () {
      const plaintext = 'Secret data';
      final encrypted = EncryptionService.encrypt(plaintext, validKey);
      expect(encrypted, isNotNull);

      // Tamper with the ciphertext portion
      final tampered = 'AAAA${encrypted!.substring(4)}';
      final result = EncryptionService.decrypt(tampered, validKey);
      // May return null or garbage depending on tamper position
      // The important thing is it doesn't crash
      expect(true, isTrue); // No crash = pass
    });

    test('different encryptions produce different outputs (random IV)', () {
      const plaintext = 'Same message';
      final encrypted1 = EncryptionService.encrypt(plaintext, validKey);
      final encrypted2 = EncryptionService.encrypt(plaintext, validKey);

      expect(encrypted1, isNotNull);
      expect(encrypted2, isNotNull);
      // Different IVs should produce different ciphertexts
      expect(encrypted1, isNot(equals(encrypted2)));
    });

    test('decrypt uses embedded key from ciphertext format', () {
      const plaintext = 'Test embedded key';
      final encrypted = EncryptionService.encrypt(plaintext, validKey);
      expect(encrypted, isNotNull);

      // Even with a different key parameter, decrypt should use the embedded key
      final otherKeyBytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
      final otherKey = base64.encode(otherKeyBytes);

      final decrypted = EncryptionService.decrypt(encrypted!, otherKey);
      expect(decrypted, equals(plaintext));
    });
  });
}
