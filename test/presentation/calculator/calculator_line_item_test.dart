import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Property 5: Calculator line-item total formula
///
/// For any product with a known unit price and isipeti (pieces-per-carton),
/// and any non-negative qty (dus) and pcs values where pcs < isipeti,
/// the computed line-item total SHALL equal:
///   (qty * unitPrice) + (pcs * perPiecePrice).round()
/// where perPiecePrice = unitPrice / isipeti
///
/// **Validates: Requirements 13.2**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from CalculatorController.addProduct()
//
// final perPiecePrice = unitPrice / isipeti;
// final lineTotal = (qty * unitPrice) + (pcs * perPiecePrice).round();
// ═══════════════════════════════════════════════════════════════════════════════

/// Calculates the line-item total for a product in the calculator.
/// This mirrors the controller's addProduct() line-item calculation.
///
/// Formula: (qty * unitPrice) + (pcs * (unitPrice / isipeti)).round()
int calculateLineItemTotal(int qty, int pcs, int unitPrice, int isipeti) {
  final effectiveIsipeti = isipeti > 0 ? isipeti : 1;
  final perPiecePrice = unitPrice / effectiveIsipeti;
  final lineTotal = (qty * unitPrice) + (pcs * perPiecePrice).round();
  return lineTotal;
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  group('Property 5 — Calculator line-item total formula', () {
    test('lineTotal == (qty * unitPrice) + (pcs * unitPrice / isipeti).round() for random inputs',
        () {
      for (int i = 0; i < 100; i++) {
        final qty = random.nextInt(1000); // 0-999
        final isipeti = 1 + random.nextInt(48); // 1-48
        final pcs = random.nextInt(isipeti); // 0 to isipeti-1
        final unitPrice = 1 + random.nextInt(999999); // 1-999999

        final result = calculateLineItemTotal(qty, pcs, unitPrice, isipeti);

        // Expected: (qty * unitPrice) + (pcs * (unitPrice / isipeti)).round()
        final perPiecePrice = unitPrice / isipeti;
        final expected = (qty * unitPrice) + (pcs * perPiecePrice).round();

        expect(result, equals(expected),
            reason: 'qty=$qty, pcs=$pcs, unitPrice=$unitPrice, isipeti=$isipeti: '
                'expected $expected but got $result');
      }
    });

    test('lineTotal is 0 when qty=0 and pcs=0', () {
      for (int i = 0; i < 50; i++) {
        final unitPrice = 1 + random.nextInt(999999);
        final isipeti = 1 + random.nextInt(48);

        final result = calculateLineItemTotal(0, 0, unitPrice, isipeti);
        expect(result, equals(0),
            reason: 'With qty=0 and pcs=0, line total should be 0');
      }
    });

    test('lineTotal equals qty * unitPrice when pcs=0', () {
      for (int i = 0; i < 50; i++) {
        final qty = 1 + random.nextInt(999);
        final unitPrice = 1 + random.nextInt(999999);
        final isipeti = 1 + random.nextInt(48);

        final result = calculateLineItemTotal(qty, 0, unitPrice, isipeti);
        expect(result, equals(qty * unitPrice),
            reason: 'With pcs=0, line total should be qty*unitPrice');
      }
    });

    test('lineTotal with pcs only (qty=0) equals per-piece cost rounded', () {
      for (int i = 0; i < 50; i++) {
        final isipeti = 1 + random.nextInt(48);
        final pcs = 1 + random.nextInt(isipeti - 1 > 0 ? isipeti - 1 : 1);
        final unitPrice = 1 + random.nextInt(999999);

        final result = calculateLineItemTotal(0, pcs, unitPrice, isipeti);
        final expected = (pcs * (unitPrice / isipeti)).round();

        expect(result, equals(expected),
            reason: 'With qty=0, line total should be (pcs * unitPrice/isipeti).round()');
      }
    });

    test('lineTotal with isipeti=1 means pcs cost equals pcs * unitPrice', () {
      for (int i = 0; i < 50; i++) {
        final qty = random.nextInt(100);
        final pcs = random.nextInt(1); // 0 since pcs < isipeti (isipeti=1)
        final unitPrice = 1 + random.nextInt(999999);

        final result = calculateLineItemTotal(qty, pcs, unitPrice, 1);
        // perPiecePrice = unitPrice / 1 = unitPrice
        final expected = (qty * unitPrice) + (pcs * unitPrice);
        expect(result, equals(expected));
      }
    });

    test('lineTotal is always non-negative for valid inputs', () {
      for (int i = 0; i < 100; i++) {
        final qty = random.nextInt(1000);
        final isipeti = 1 + random.nextInt(48);
        final pcs = random.nextInt(isipeti);
        final unitPrice = 1 + random.nextInt(999999);

        final result = calculateLineItemTotal(qty, pcs, unitPrice, isipeti);
        expect(result, greaterThanOrEqualTo(0),
            reason: 'Line total should never be negative for valid inputs');
      }
    });
  });
}
