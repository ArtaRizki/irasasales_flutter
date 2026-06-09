import 'package:flutter_test/flutter_test.dart';
import 'package:irasasales_flutter/services/crash_reporter_so_logging.dart';

void main() {
  group('CrashReporterSOLogging', () {
    group('parseItemKey', () {
      test('parses a valid pipe-delimited item key string', () {
        const value = 'PROD001|15000|3|5';
        final result = CrashReporterSOLogging.parseItemKey(value);

        expect(result, isNotNull);
        expect(result!['idprod'], equals('PROD001'));
        expect(result['harga'], equals(15000));
        expect(result['qty'], equals(3));
        expect(result['poin'], equals(5));
      });

      test('parses item key with zero values', () {
        const value = 'ABC123|0|0|0';
        final result = CrashReporterSOLogging.parseItemKey(value);

        expect(result, isNotNull);
        expect(result!['idprod'], equals('ABC123'));
        expect(result['harga'], equals(0));
        expect(result['qty'], equals(0));
        expect(result['poin'], equals(0));
      });

      test('parses item key with large values', () {
        const value = 'X999|9999999|100|50';
        final result = CrashReporterSOLogging.parseItemKey(value);

        expect(result, isNotNull);
        expect(result!['idprod'], equals('X999'));
        expect(result['harga'], equals(9999999));
        expect(result['qty'], equals(100));
        expect(result['poin'], equals(50));
      });

      test('returns null for too few parts', () {
        const value = 'PROD001|15000|3';
        final result = CrashReporterSOLogging.parseItemKey(value);
        expect(result, isNull);
      });

      test('returns null for too many parts', () {
        const value = 'PROD001|15000|3|5|extra';
        final result = CrashReporterSOLogging.parseItemKey(value);
        expect(result, isNull);
      });

      test('returns null for empty string', () {
        final result = CrashReporterSOLogging.parseItemKey('');
        expect(result, isNull);
      });

      test('handles non-numeric harga gracefully (defaults to 0)', () {
        const value = 'PROD001|abc|3|5';
        final result = CrashReporterSOLogging.parseItemKey(value);

        expect(result, isNotNull);
        expect(result!['harga'], equals(0));
      });

      test('handles empty productId', () {
        const value = '|15000|3|5';
        final result = CrashReporterSOLogging.parseItemKey(value);

        expect(result, isNotNull);
        expect(result!['idprod'], equals(''));
        expect(result['harga'], equals(15000));
      });
    });

    group('format consistency', () {
      test('delimiter is pipe character', () {
        expect(CrashReporterSOLogging.delimiter, equals('|'));
      });

      test('format and parse round-trip preserves all values', () {
        const productId = 'PROD001';
        const harga = 25000;
        const qty = 10;
        const poin = 7;

        // Simulate the format used in logOrderContext
        final formatted =
            '$productId${CrashReporterSOLogging.delimiter}$harga${CrashReporterSOLogging.delimiter}$qty${CrashReporterSOLogging.delimiter}$poin';
        final parsed = CrashReporterSOLogging.parseItemKey(formatted);

        expect(parsed, isNotNull);
        expect(parsed!['idprod'], equals(productId));
        expect(parsed['harga'], equals(harga));
        expect(parsed['qty'], equals(qty));
        expect(parsed['poin'], equals(poin));
      });
    });
  });
}
