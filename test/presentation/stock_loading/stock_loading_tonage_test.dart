import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Property 12: Stock loading tonage calculation
///
/// For any product with a known tonage-per-dus value and pcs-to-dus
/// conversion ratio, and any non-negative dus and pcs quantities,
/// the computed tonage SHALL equal `(dus + pcs / isipeti) * tonagePerDus`.
///
/// **Validates: Requirements 15.2**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from StockLoadingController.calculateTonage()
//
// double calculateTonage(String produkId, int dus, int pcs) {
//   final isipeti = product.isipeti > 0 ? product.isipeti : 1;
//   final tonagePerDus = product.tonage;
//   return (dus + pcs / isipeti) * tonagePerDus;
// }
// ═══════════════════════════════════════════════════════════════════════════════

/// Calculates tonage for a stock loading product line.
/// This mirrors the controller's calculateTonage() logic.
///
/// Formula: (dus + pcs / isipeti) * tonagePerDus
double calculateTonage(int dus, int pcs, int isipeti, double tonagePerDus) {
  final effectiveIsipeti = isipeti > 0 ? isipeti : 1;
  return (dus + pcs / effectiveIsipeti) * tonagePerDus;
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  group('Property 12 — Stock loading tonage calculation', () {
    test('tonage == (dus + pcs / isipeti) * tonagePerDus for random inputs', () {
      for (int i = 0; i < 100; i++) {
        final dus = random.nextInt(1000); // 0-999
        final pcs = random.nextInt(1000); // 0-999
        final isipeti = 1 + random.nextInt(48); // 1-48
        // tonagePerDus: 0.01 to 10.0
        final tonagePerDus = 0.01 + random.nextDouble() * 9.99;

        final result = calculateTonage(dus, pcs, isipeti, tonagePerDus);

        // Expected: (dus + pcs / isipeti) * tonagePerDus
        final expected = (dus + pcs / isipeti) * tonagePerDus;

        expect(result, closeTo(expected, 1e-10),
            reason: 'dus=$dus, pcs=$pcs, isipeti=$isipeti, tonagePerDus=$tonagePerDus: '
                'expected $expected but got $result');
      }
    });

    test('tonage is 0 when dus=0 and pcs=0', () {
      for (int i = 0; i < 50; i++) {
        final isipeti = 1 + random.nextInt(48);
        final tonagePerDus = 0.01 + random.nextDouble() * 9.99;

        final result = calculateTonage(0, 0, isipeti, tonagePerDus);
        expect(result, equals(0.0),
            reason: 'Tonage should be 0 when both dus and pcs are 0');
      }
    });

    test('tonage equals dus * tonagePerDus when pcs=0', () {
      for (int i = 0; i < 50; i++) {
        final dus = 1 + random.nextInt(999);
        final isipeti = 1 + random.nextInt(48);
        final tonagePerDus = 0.01 + random.nextDouble() * 9.99;

        final result = calculateTonage(dus, 0, isipeti, tonagePerDus);
        final expected = dus * tonagePerDus;

        expect(result, closeTo(expected, 1e-10),
            reason: 'With pcs=0, tonage should equal dus * tonagePerDus');
      }
    });

    test('tonage with pcs only (dus=0) equals (pcs/isipeti) * tonagePerDus', () {
      for (int i = 0; i < 50; i++) {
        final pcs = 1 + random.nextInt(999);
        final isipeti = 1 + random.nextInt(48);
        final tonagePerDus = 0.01 + random.nextDouble() * 9.99;

        final result = calculateTonage(0, pcs, isipeti, tonagePerDus);
        final expected = (pcs / isipeti) * tonagePerDus;

        expect(result, closeTo(expected, 1e-10),
            reason: 'With dus=0, tonage should equal (pcs/isipeti) * tonagePerDus');
      }
    });

    test('tonage is always non-negative for valid inputs', () {
      for (int i = 0; i < 100; i++) {
        final dus = random.nextInt(1000);
        final pcs = random.nextInt(1000);
        final isipeti = 1 + random.nextInt(48);
        final tonagePerDus = 0.01 + random.nextDouble() * 9.99;

        final result = calculateTonage(dus, pcs, isipeti, tonagePerDus);
        expect(result, greaterThanOrEqualTo(0.0),
            reason: 'Tonage should never be negative for valid inputs');
      }
    });

    test('tonage scales linearly with tonagePerDus', () {
      for (int i = 0; i < 50; i++) {
        final dus = 1 + random.nextInt(100);
        final pcs = random.nextInt(48);
        final isipeti = 1 + random.nextInt(48);
        final tonagePerDus = 0.5 + random.nextDouble() * 5.0;
        final scale = 2.0;

        final result1 = calculateTonage(dus, pcs, isipeti, tonagePerDus);
        final result2 = calculateTonage(dus, pcs, isipeti, tonagePerDus * scale);

        expect(result2, closeTo(result1 * scale, 1e-9),
            reason: 'Tonage should scale linearly with tonagePerDus');
      }
    });
  });
}
