import 'dart:convert';
import 'dart:math';

import 'package:glados/glados.dart';
import 'package:irasasales_flutter/services/encryption_service.dart';

/// Custom generator for valid 16-byte AES keys encoded as Base64.
/// Generates a list of 16 random bytes (0-255) and base64-encodes it.
Generator<String> _validBase64Key() {
  return any
      .listWithLength(16, any.intInRange(0, 256))
      .map((bytes) => base64.encode(bytes));
}

/// Custom generator for non-empty plaintext strings.
/// Uses a mix of ASCII letters and digits to ensure valid non-empty content.
Generator<String> _nonEmptyPlaintext() {
  return any.nonEmptyLetterOrDigits;
}

void main() {
  /// **Validates: Requirements 25.1, 25.2**
  ///
  /// Property 4: AES encryption round-trip
  /// For any non-empty plaintext string and valid 16-byte key,
  /// encrypting with EncryptionService.encrypt then decrypting with
  /// EncryptionService.decrypt SHALL produce the original plaintext string.
  group('Property 4: AES encryption round-trip', () {
    // Use multiple deterministic random seeds to test the round-trip property
    // across many inputs while keeping the test deterministic.
    // Glados requires deterministic test bodies, but encrypt() uses a random IV
    // internally. We verify the property by running many iterations ourselves.
    test(
        'decrypt(encrypt(plaintext, key), key) == plaintext for all inputs', () {
      final random = Random(42);

      for (var i = 0; i < 100; i++) {
        // Generate random non-empty plaintext
        final plaintextLength = random.nextInt(200) + 1;
        final plaintext = String.fromCharCodes(
          List.generate(plaintextLength, (_) => random.nextInt(94) + 32),
        );

        // Generate valid 16-byte key
        final keyBytes = List.generate(16, (_) => random.nextInt(256));
        final key = base64.encode(keyBytes);

        final encrypted = EncryptionService.encrypt(plaintext, key);
        expect(encrypted, isNotNull,
            reason:
                'encrypt should not return null for valid plaintext and key '
                '(iteration $i, plaintext="${plaintext.substring(0, plaintext.length.clamp(0, 20))}...")');

        final decrypted = EncryptionService.decrypt(encrypted!, key);
        expect(decrypted, equals(plaintext),
            reason:
                'decrypt(encrypt(plaintext, key), key) should equal plaintext '
                '(iteration $i)');
      }
    });

    // Test with unicode characters
    test('round-trip works with unicode and special characters', () {
      final random = Random(123);

      final unicodeStrings = [
        'こんにちは世界',
        '🎉🎊🎈',
        'Tes Bahasa Indonesia: ñoño café',
        'Привет мир',
        '中文测试',
        'مرحبا بالعالم',
        '🔐 encrypted 🔑 data 🗝️',
        'tab\there\nnewline',
        'special: !@#\$%^&*()_+-=[]{}|;:,.<>?',
        'mixed: ABC123こんにちは🌍',
      ];

      for (final plaintext in unicodeStrings) {
        final keyBytes = List.generate(16, (_) => random.nextInt(256));
        final key = base64.encode(keyBytes);

        final encrypted = EncryptionService.encrypt(plaintext, key);
        expect(encrypted, isNotNull,
            reason: 'encrypt should not return null for "$plaintext"');

        final decrypted = EncryptionService.decrypt(encrypted!, key);
        expect(decrypted, equals(plaintext),
            reason: 'round-trip should preserve "$plaintext"');
      }
    });

    // Test with various key patterns
    test('round-trip works with edge-case keys', () {
      const plaintext = 'test message for key variations';

      final edgeCaseKeys = [
        base64.encode(List.filled(16, 0)), // all zeros
        base64.encode(List.filled(16, 255)), // all 0xFF
        base64.encode(List.generate(16, (i) => i)), // sequential
        base64.encode(List.generate(16, (i) => 255 - i)), // reverse sequential
        base64.encode(List.filled(16, 0xAA)), // alternating bits
      ];

      for (final key in edgeCaseKeys) {
        final encrypted = EncryptionService.encrypt(plaintext, key);
        expect(encrypted, isNotNull,
            reason: 'encrypt should not return null for key $key');

        final decrypted = EncryptionService.decrypt(encrypted!, key);
        expect(decrypted, equals(plaintext),
            reason: 'round-trip should work with key $key');
      }
    });

    // Property: decrypt returns null on invalid ciphertext (graceful failure)
    Glados(_validBase64Key()).test(
      'decrypt returns null on invalid ciphertext (graceful failure)',
      (key) {
        // Invalid ciphertext without proper format
        expect(EncryptionService.decrypt('invalid_data', key), isNull);

        // Missing yyy separator
        expect(EncryptionService.decrypt('abc123xxxkey_only', key), isNull);

        // Random garbage with proper separators but invalid Base64
        expect(EncryptionService.decrypt('!!!xxx@@@yyy###', key), isNull);

        // Empty string
        expect(EncryptionService.decrypt('', key), isNull);
      },
    );
  });
}
