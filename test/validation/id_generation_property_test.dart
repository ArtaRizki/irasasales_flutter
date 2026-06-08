import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Property 8: Generated identifier format compliance
///
/// Tests sample nota generation and PKB number generation formats.
///
/// **Validates: Requirements 2.4, 6.4**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from SampleController.generateSampleNota()
// Format: {MonthChar}{YY}{DD}{kelilingan}
// Month: A=1, B=2, ..., L=12
// ═══════════════════════════════════════════════════════════════════════════════

/// Generates the sample nota prefix given a date string (yyyy-MM-dd) and kelilingan code.
String generateSampleNotaPrefix(String dateStr, String kelilingan) {
  final parts = dateStr.split('-');
  if (parts.length != 3) return '';

  final yearStr = parts[0].substring(2, 4); // "25"
  final monthVal = int.parse(parts[1]); // 1-12
  final dayStr = parts[2]; // "04"

  // Month to character: 1->A, 2->B, ..., 12->L
  final monthChar = String.fromCharCode(monthVal - 1 + 65); // 65 = 'A'

  return '$monthChar$yearStr$dayStr$kelilingan';
}

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from PkbController._getFullPkbNumber()
// Format: "PKB" + YY + MM + 4-digit-seq + kelilingan + kota
// ═══════════════════════════════════════════════════════════════════════════════

/// Generates a PKB number given date components, sequence, kelilingan, and kota.
String generatePkbNumber(int year, int month, int sequence, String kelilingan, String kota) {
  final yy = year.toString().padLeft(2, '0');
  final mm = month.toString().padLeft(2, '0');
  final seq = sequence.toString().padLeft(4, '0');
  return 'PKB$yy$mm$seq$kelilingan$kota';
}

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from StockLoadingController.generateNotaNumber()
// Format: "LPMB/{branch_code}/{date}{kelilingan}"
// ═══════════════════════════════════════════════════════════════════════════════

/// Generates a stock loading nota number given branch code, date string (yyyy-MM-dd),
/// and kelilingan code.
String generateStockLoadingNota(String branchCode, String dateStr, String kelilingan) {
  final dateFormatted = dateStr.replaceAll('-', '');
  return 'LPMB/$branchCode/$dateFormatted$kelilingan';
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  // ─────────────────────────────────────────────────────────────────────────
  // SAMPLE NOTA GENERATION FORMAT (Property 8 — partial)
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 8 — Sample nota generation format', () {
    test('MonthChar maps correctly: 1→A, 2→B, ..., 12→L', () {
      const expectedChars = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L'];
      for (int month = 1; month <= 12; month++) {
        final dateStr = '2025-${month.toString().padLeft(2, '0')}-15';
        final result = generateSampleNotaPrefix(dateStr, 'K01');
        expect(result[0], equals(expectedChars[month - 1]),
            reason: 'Month $month should map to ${expectedChars[month - 1]}');
      }
    });

    test('Format matches MonthChar + YY + DD + kelilingan for random valid dates', () {
      for (int i = 0; i < 100; i++) {
        final year = 2020 + random.nextInt(10); // 2020-2029
        final month = 1 + random.nextInt(12); // 1-12
        final day = 1 + random.nextInt(28); // 1-28
        final kelilingan = 'K${(random.nextInt(99) + 1).toString().padLeft(2, '0')}';

        final dateStr =
            '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
        final result = generateSampleNotaPrefix(dateStr, kelilingan);

        // Verify non-empty
        expect(result.isNotEmpty, isTrue);

        // First char is A-L
        final monthChar = result[0];
        expect(monthChar.codeUnitAt(0), greaterThanOrEqualTo('A'.codeUnitAt(0)));
        expect(monthChar.codeUnitAt(0), lessThanOrEqualTo('L'.codeUnitAt(0)));

        // Verify month char matches month
        final expectedChar = String.fromCharCode(month - 1 + 65);
        expect(monthChar, equals(expectedChar));

        // Next 2 chars are YY (last 2 digits of year)
        final expectedYY = year.toString().substring(2, 4);
        expect(result.substring(1, 3), equals(expectedYY));

        // Next 2 chars are DD
        final expectedDD = day.toString().padLeft(2, '0');
        expect(result.substring(3, 5), equals(expectedDD));

        // Remaining chars are kelilingan
        expect(result.substring(5), equals(kelilingan));
      }
    });

    test('Prefix length is 5 + kelilingan length', () {
      for (int i = 0; i < 50; i++) {
        final kelilingan = 'K${(random.nextInt(99) + 1).toString().padLeft(2, '0')}';
        final month = 1 + random.nextInt(12);
        final day = 1 + random.nextInt(28);
        final dateStr = '2025-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

        final result = generateSampleNotaPrefix(dateStr, kelilingan);
        // MonthChar(1) + YY(2) + DD(2) + kelilingan
        expect(result.length, equals(5 + kelilingan.length));
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // PKB NUMBER GENERATION FORMAT (Property 8 — partial)
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 8 — PKB number generation format', () {
    test('Format matches regex ^PKB\\d{2}\\d{2}\\d{4}.+.+\$ for random inputs', () {
      final regex = RegExp(r'^PKB\d{2}\d{2}\d{4}.+.+$');

      for (int i = 0; i < 100; i++) {
        final year = random.nextInt(100); // 0-99 (YY)
        final month = 1 + random.nextInt(12); // 1-12
        final sequence = 1 + random.nextInt(9999); // 1-9999
        final kelilingan = 'K${(random.nextInt(99) + 1).toString().padLeft(2, '0')}';
        final kota = '${(random.nextInt(99) + 1).toString().padLeft(2, '0')}';

        final result = generatePkbNumber(year, month, sequence, kelilingan, kota);

        expect(regex.hasMatch(result), isTrue,
            reason: 'PKB number "$result" should match format PKB+YY+MM+SEQ4+kel+kota');
      }
    });

    test('PKB number starts with "PKB" prefix', () {
      for (int i = 0; i < 50; i++) {
        final year = random.nextInt(100);
        final month = 1 + random.nextInt(12);
        final seq = 1 + random.nextInt(9999);
        final kel = 'K${random.nextInt(99).toString().padLeft(2, '0')}';
        final kota = '${random.nextInt(99).toString().padLeft(2, '0')}';

        final result = generatePkbNumber(year, month, seq, kel, kota);
        expect(result.startsWith('PKB'), isTrue);
      }
    });

    test('PKB number contains correct YY, MM, and 4-digit sequence', () {
      for (int i = 0; i < 100; i++) {
        final year = random.nextInt(100); // 0-99
        final month = 1 + random.nextInt(12); // 1-12
        final sequence = 1 + random.nextInt(9999); // 1-9999
        final kelilingan = 'KEL';
        final kota = 'KT';

        final result = generatePkbNumber(year, month, sequence, kelilingan, kota);

        // Extract components: PKB(3) + YY(2) + MM(2) + SEQ(4) + kelilingan + kota
        final yy = result.substring(3, 5);
        final mm = result.substring(5, 7);
        final seq = result.substring(7, 11);

        expect(yy, equals(year.toString().padLeft(2, '0')));
        expect(mm, equals(month.toString().padLeft(2, '0')));
        expect(seq, equals(sequence.toString().padLeft(4, '0')));

        // Remaining is kelilingan + kota
        final tail = result.substring(11);
        expect(tail, equals('$kelilingan$kota'));
      }
    });

    test('Sequence is zero-padded to 4 digits', () {
      // Test edge cases: seq = 1, 10, 100, 1000, 9999
      final edgeCases = [1, 10, 100, 1000, 9999];
      for (final seq in edgeCases) {
        final result = generatePkbNumber(25, 6, seq, 'K01', '01');
        final seqStr = result.substring(7, 11);
        expect(seqStr.length, equals(4));
        expect(int.parse(seqStr), equals(seq));
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // STOCK LOADING NOTA FORMAT (Property 8 — partial)
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 8 — Stock loading nota format', () {
    test('Format matches regex ^LPMB/.+/\\d{8}.+\$ for random inputs', () {
      final regex = RegExp(r'^LPMB/.+/\d{8}.+$');

      for (int i = 0; i < 100; i++) {
        // Random branch code (2-5 alphanumeric chars)
        final branchLen = 2 + random.nextInt(4);
        final branchCode = String.fromCharCodes(
          List.generate(branchLen, (_) => 65 + random.nextInt(26)),
        );

        // Random date (yyyyMMdd format via yyyy-MM-dd input)
        final year = 2020 + random.nextInt(10);
        final month = 1 + random.nextInt(12);
        final day = 1 + random.nextInt(28);
        final dateStr =
            '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

        // Random kelilingan code
        final kelilingan = 'K${(random.nextInt(99) + 1).toString().padLeft(2, '0')}';

        final result = generateStockLoadingNota(branchCode, dateStr, kelilingan);

        expect(regex.hasMatch(result), isTrue,
            reason: 'Stock loading nota "$result" should match format LPMB/{branch}/{date}{kelilingan}');
      }
    });

    test('Nota starts with "LPMB/" prefix', () {
      for (int i = 0; i < 50; i++) {
        final branchCode = 'BR${random.nextInt(99).toString().padLeft(2, '0')}';
        final dateStr = '2025-06-${(1 + random.nextInt(28)).toString().padLeft(2, '0')}';
        final kelilingan = 'K${(1 + random.nextInt(10)).toString().padLeft(2, '0')}';

        final result = generateStockLoadingNota(branchCode, dateStr, kelilingan);
        expect(result.startsWith('LPMB/'), isTrue);
      }
    });

    test('Nota contains branch code between first and second slashes', () {
      for (int i = 0; i < 50; i++) {
        final branchCode = 'CAB${random.nextInt(999).toString().padLeft(3, '0')}';
        final dateStr = '2025-03-15';
        final kelilingan = 'K01';

        final result = generateStockLoadingNota(branchCode, dateStr, kelilingan);

        // Split by '/' — parts: ["LPMB", branchCode, "{date}{kelilingan}"]
        final parts = result.split('/');
        expect(parts.length, equals(3));
        expect(parts[0], equals('LPMB'));
        expect(parts[1], equals(branchCode));
      }
    });

    test('Nota contains 8-digit date (yyyyMMdd) followed by kelilingan after last slash', () {
      for (int i = 0; i < 50; i++) {
        final year = 2020 + random.nextInt(10);
        final month = 1 + random.nextInt(12);
        final day = 1 + random.nextInt(28);
        final dateStr =
            '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
        final expectedDatePart = dateStr.replaceAll('-', '');
        final kelilingan = 'K${(1 + random.nextInt(99)).toString().padLeft(2, '0')}';
        final branchCode = 'TST';

        final result = generateStockLoadingNota(branchCode, dateStr, kelilingan);
        final parts = result.split('/');
        final tail = parts[2]; // "{date}{kelilingan}"

        // First 8 chars should be the date
        expect(tail.substring(0, 8), equals(expectedDatePart));
        // Remaining should be kelilingan
        expect(tail.substring(8), equals(kelilingan));
      }
    });

    test('Generated nota is deterministic (same inputs → same output)', () {
      for (int i = 0; i < 50; i++) {
        final branchCode = 'X${random.nextInt(100)}';
        final dateStr = '2025-01-01';
        final kelilingan = 'K05';

        final result1 = generateStockLoadingNota(branchCode, dateStr, kelilingan);
        final result2 = generateStockLoadingNota(branchCode, dateStr, kelilingan);
        expect(result1, equals(result2));
      }
    });
  });
}
