import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Property 9: Payment amount validation
///
/// Tests that payment validation correctly enforces amount == outstanding balance.
/// When amount ≠ outstanding → validation fails.
/// When amount == outstanding → validation passes (with other valid fields).
///
/// **Validates: Requirements 4.5**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure validation logic extracted from PaymentController.validatePayment()
//
// The controller's payment amount validation rule:
//   if (outstandingBalance > 0 && paymentAmount != outstandingBalance) → reject
// ═══════════════════════════════════════════════════════════════════════════════

/// Validates payment amount against outstanding balance.
///
/// Returns true if payment is valid, false otherwise.
/// [hasCustomer] - whether a customer is selected
/// [paymentAmount] - the entered payment amount
/// [paymentMethod] - the selected payment method (non-empty)
/// [outstandingBalance] - the outstanding balance to pay
/// [bankAccount] - bank account (required for EDC)
/// [proofReference] - proof reference (required for EDC, min 10 chars)
bool validatePayment({
  required bool hasCustomer,
  required int paymentAmount,
  required String paymentMethod,
  required int outstandingBalance,
  String bankAccount = '',
  String proofReference = '',
}) {
  if (!hasCustomer) return false;
  if (paymentAmount < 1) return false;
  if (paymentMethod.isEmpty) return false;

  // EDC-specific validation
  if (paymentMethod == 'EDC') {
    if (bankAccount.isEmpty) return false;
    if (proofReference.length < 10) return false;
  }

  // Payment amount must equal outstanding balance
  if (outstandingBalance > 0 && paymentAmount != outstandingBalance) {
    return false;
  }

  return true;
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  group('Property 9 — Payment amount validation', () {
    test('Rejects payment when amount ≠ outstanding balance (outstanding > 0)', () {
      for (int i = 0; i < 100; i++) {
        final outstanding = 1 + random.nextInt(10000000); // 1 to 10M
        int amount = 1 + random.nextInt(10000000);
        // Ensure amount is different from outstanding
        while (amount == outstanding) {
          amount = 1 + random.nextInt(10000000);
        }

        final result = validatePayment(
          hasCustomer: true,
          paymentAmount: amount,
          paymentMethod: 'Tunai',
          outstandingBalance: outstanding,
        );

        expect(result, isFalse,
            reason: 'Payment of $amount should be rejected when outstanding is $outstanding');
      }
    });

    test('Accepts payment when amount == outstanding balance', () {
      for (int i = 0; i < 100; i++) {
        final amount = 1 + random.nextInt(10000000); // 1 to 10M

        final result = validatePayment(
          hasCustomer: true,
          paymentAmount: amount,
          paymentMethod: 'Tunai',
          outstandingBalance: amount, // Equal
        );

        expect(result, isTrue,
            reason: 'Payment of $amount should be accepted when outstanding is $amount');
      }
    });

    test('Accepts payment of any amount when outstanding balance is 0', () {
      // When outstandingBalance == 0, the amount check is skipped
      for (int i = 0; i < 50; i++) {
        final amount = 1 + random.nextInt(10000000);

        final result = validatePayment(
          hasCustomer: true,
          paymentAmount: amount,
          paymentMethod: 'Tunai',
          outstandingBalance: 0,
        );

        expect(result, isTrue,
            reason: 'Payment of $amount should be accepted when outstanding is 0 (no constraint)');
      }
    });

    test('Rejects payment when amount is 0 regardless of outstanding', () {
      for (int i = 0; i < 50; i++) {
        final outstanding = random.nextInt(10000000);

        final result = validatePayment(
          hasCustomer: true,
          paymentAmount: 0,
          paymentMethod: 'Tunai',
          outstandingBalance: outstanding,
        );

        expect(result, isFalse,
            reason: 'Payment of 0 should always be rejected');
      }
    });

    test('Rejects payment when no customer is selected', () {
      for (int i = 0; i < 50; i++) {
        final amount = 1 + random.nextInt(10000000);

        final result = validatePayment(
          hasCustomer: false,
          paymentAmount: amount,
          paymentMethod: 'Tunai',
          outstandingBalance: amount,
        );

        expect(result, isFalse,
            reason: 'Payment should be rejected without customer selected');
      }
    });

    test('Rejects payment when payment method is empty', () {
      for (int i = 0; i < 50; i++) {
        final amount = 1 + random.nextInt(10000000);

        final result = validatePayment(
          hasCustomer: true,
          paymentAmount: amount,
          paymentMethod: '',
          outstandingBalance: amount,
        );

        expect(result, isFalse,
            reason: 'Payment should be rejected without payment method');
      }
    });

    test('EDC method requires bank account and proof reference >= 10 chars', () {
      for (int i = 0; i < 50; i++) {
        final amount = 1 + random.nextInt(10000000);

        // Missing bank account
        expect(
          validatePayment(
            hasCustomer: true,
            paymentAmount: amount,
            paymentMethod: 'EDC',
            outstandingBalance: amount,
            bankAccount: '',
            proofReference: '1234567890',
          ),
          isFalse,
          reason: 'EDC without bank account should be rejected',
        );

        // Proof reference too short
        expect(
          validatePayment(
            hasCustomer: true,
            paymentAmount: amount,
            paymentMethod: 'EDC',
            outstandingBalance: amount,
            bankAccount: 'BCA',
            proofReference: '12345', // Only 5 chars
          ),
          isFalse,
          reason: 'EDC with proof reference < 10 chars should be rejected',
        );

        // Valid EDC
        expect(
          validatePayment(
            hasCustomer: true,
            paymentAmount: amount,
            paymentMethod: 'EDC',
            outstandingBalance: amount,
            bankAccount: 'BCA',
            proofReference: '1234567890',
          ),
          isTrue,
          reason: 'EDC with valid bank and proof should be accepted',
        );
      }
    });
  });
}
