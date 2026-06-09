import 'package:flutter_test/flutter_test.dart';
import 'package:irasasales_flutter/presentation/sales_order/payment_bottom_sheet_controller.dart';

void main() {
  late PaymentBottomSheetController controller;

  setUp(() {
    controller = PaymentBottomSheetController();
  });

  group('PaymentBottomSheetController — validateSplitPayment', () {
    test('returns true when sum of amounts equals transaction total', () {
      controller.transactionTotal.value = 100000;
      controller.amount1.value = 60000;
      controller.amount2.value = 40000;

      expect(controller.validateSplitPayment(), isTrue);
    });

    test('returns true when only amount1 is used (amount2 = 0)', () {
      controller.transactionTotal.value = 75000;
      controller.amount1.value = 75000;
      controller.amount2.value = 0;

      expect(controller.validateSplitPayment(), isTrue);
    });

    test('returns false when sum is less than transaction total', () {
      controller.transactionTotal.value = 100000;
      controller.amount1.value = 50000;
      controller.amount2.value = 30000;

      expect(controller.validateSplitPayment(), isFalse);
    });

    test('returns false when sum exceeds transaction total', () {
      controller.transactionTotal.value = 100000;
      controller.amount1.value = 60000;
      controller.amount2.value = 50000;

      expect(controller.validateSplitPayment(), isFalse);
    });

    test('returns true when total is zero and both amounts are zero', () {
      controller.transactionTotal.value = 0;
      controller.amount1.value = 0;
      controller.amount2.value = 0;

      expect(controller.validateSplitPayment(), isTrue);
    });
  });

  group('PaymentBottomSheetController — getPaymentData', () {
    test('returns structured payment map with all fields', () {
      controller.paymentMethod1.value = 'Tunai';
      controller.paymentMethod2.value = 'EDC';
      controller.amount1.value = 60000;
      controller.amount2.value = 40000;
      controller.selectedBank.value = 'BCA';
      controller.buktiRef.value = 'REF123456';
      controller.transactionTotal.value = 100000;

      final data = controller.getPaymentData();

      expect(data['cara_bayar_1'], equals('Tunai'));
      expect(data['cara_bayar_2'], equals('EDC'));
      expect(data['amount_1'], equals(60000));
      expect(data['amount_2'], equals(40000));
      expect(data['bank'], equals('BCA'));
      expect(data['bukti'], equals('REF123456'));
      expect(data['total'], equals(100000));
    });

    test('returns empty strings for unused fields', () {
      controller.paymentMethod1.value = 'Tunai';
      controller.amount1.value = 50000;
      controller.transactionTotal.value = 50000;

      final data = controller.getPaymentData();

      expect(data['cara_bayar_2'], equals(''));
      expect(data['bank'], equals(''));
      expect(data['bukti'], equals(''));
    });
  });

  group('PaymentBottomSheetController — validateDetailVsHeader', () {
    test('returns false (no mismatch) when detail sums match header', () {
      final cartItems = [
        {'jumlah': 10000, 'diskon': 500, 'qty': 2, 'harga': 5000},
        {'jumlah': 15000, 'diskon': 750, 'qty': 3, 'harga': 5000},
      ];

      final result = controller.validateDetailVsHeader(
        cartItems,
        25000, // orderHeaderBruto = 10000 + 15000
        1250.0, // headerDiskon = 500 + 750
      );

      expect(result, isFalse);
      expect(controller.hasMismatchPembayaran.value, isFalse);
    });

    test('returns true (mismatch) when sumJumlahDetail != orderHeaderBruto', () {
      final cartItems = [
        {'jumlah': 10000, 'diskon': 500, 'qty': 2, 'harga': 5000},
        {'jumlah': 15000, 'diskon': 750, 'qty': 3, 'harga': 5000},
      ];

      final result = controller.validateDetailVsHeader(
        cartItems,
        30000, // Wrong bruto (should be 25000)
        1250.0,
      );

      expect(result, isTrue);
      expect(controller.hasMismatchPembayaran.value, isTrue);
    });

    test('returns true (mismatch) when diskon difference exceeds tolerance', () {
      final cartItems = [
        {'jumlah': 10000, 'diskon': 500, 'qty': 2, 'harga': 5000},
        {'jumlah': 15000, 'diskon': 750, 'qty': 3, 'harga': 5000},
      ];

      final result = controller.validateDetailVsHeader(
        cartItems,
        25000,
        1300.0, // Wrong diskon: diff = |1250 - 1300| = 50 > 0.01
      );

      expect(result, isTrue);
      expect(controller.hasMismatchPembayaran.value, isTrue);
    });

    test('returns false when diskon difference is within tolerance', () {
      final cartItems = [
        {'jumlah': 10000, 'diskon': 500.005, 'qty': 2, 'harga': 5000},
        {'jumlah': 15000, 'diskon': 750.003, 'qty': 3, 'harga': 5000},
      ];

      // sumDiskonDetail = 1250.008
      final result = controller.validateDetailVsHeader(
        cartItems,
        25000,
        1250.01, // diff = |1250.008 - 1250.01| = 0.002 < 0.01
      );

      expect(result, isFalse);
      expect(controller.hasMismatchPembayaran.value, isFalse);
    });

    test('returns true (mismatch) when a row has jumlah != qty * harga', () {
      final cartItems = [
        {'jumlah': 10000, 'diskon': 500, 'qty': 2, 'harga': 5000}, // OK: 2*5000=10000
        {'jumlah': 16000, 'diskon': 750, 'qty': 3, 'harga': 5000}, // MISMATCH: 3*5000=15000 ≠ 16000
      ];

      final result = controller.validateDetailVsHeader(
        cartItems,
        26000, // matches 10000 + 16000
        1250.0,
      );

      expect(result, isTrue);
      expect(controller.hasMismatchPembayaran.value, isTrue);
    });

    test('handles empty cart items', () {
      final result = controller.validateDetailVsHeader([], 0, 0.0);

      expect(result, isFalse);
      expect(controller.hasMismatchPembayaran.value, isFalse);
    });

    test('handles cart items with null values gracefully', () {
      final cartItems = [
        <String, dynamic>{'jumlah': null, 'diskon': null, 'qty': null, 'harga': null},
      ];

      // All nulls default to 0: jumlah=0, diskon=0, qty=0, harga=0
      // sumJumlah=0, sumDiskon=0, row: 0 != 0*0=0 → no row mismatch
      final result = controller.validateDetailVsHeader(cartItems, 0, 0.0);

      expect(result, isFalse);
      expect(controller.hasMismatchPembayaran.value, isFalse);
    });
  });

  group('PaymentBottomSheetController — reset', () {
    test('resets all observable state', () {
      controller.paymentMethod1.value = 'Tunai';
      controller.paymentMethod2.value = 'EDC';
      controller.amount1.value = 50000;
      controller.amount2.value = 50000;
      controller.selectedBank.value = 'BCA';
      controller.buktiRef.value = 'REF123';
      controller.transactionTotal.value = 100000;
      controller.hasMismatchPembayaran.value = true;

      controller.reset();

      expect(controller.paymentMethod1.value, equals(''));
      expect(controller.paymentMethod2.value, equals(''));
      expect(controller.amount1.value, equals(0));
      expect(controller.amount2.value, equals(0));
      expect(controller.selectedBank.value, equals(''));
      expect(controller.buktiRef.value, equals(''));
      expect(controller.transactionTotal.value, equals(0));
      expect(controller.hasMismatchPembayaran.value, isFalse);
    });
  });
}
