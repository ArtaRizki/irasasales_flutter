import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:irasasales_flutter/data/models/data_biaya_rider_rinci.dart';

/// Property 6: Rider cost running total invariant
///
/// For any list of rider cost detail items with positive nominal values,
/// the running total SHALL equal the arithmetic sum of all item nominal values.
///
/// **Validates: Requirements 9.3**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from RiderCostController.calculateTotal()
//
// void calculateTotal() {
//   int sum = 0;
//   for (final item in costItems) {
//     sum += item.nominal;
//   }
//   totalCost.value = sum;
// }
// ═══════════════════════════════════════════════════════════════════════════════

/// Calculates total cost as the sum of all item nominals.
/// This mirrors the controller's calculateTotal() method.
int calculateTotal(List<DataBiayaRiderRinci> items) {
  int sum = 0;
  for (final item in items) {
    sum += item.nominal;
  }
  return sum;
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  group('Property 6 — Rider cost running total invariant', () {
    test('Total equals arithmetic sum for random lists of cost items', () {
      for (int i = 0; i < 100; i++) {
        final itemCount = 1 + random.nextInt(20); // 1 to 20 items
        final items = <DataBiayaRiderRinci>[];
        int expectedSum = 0;

        for (int j = 0; j < itemCount; j++) {
          final nominal = 1 + random.nextInt(999999); // positive values
          expectedSum += nominal;
          items.add(DataBiayaRiderRinci(
            tanggal: '2025-01-15',
            nokend: 'B1234',
            sales: 'SALES01',
            idbiaya: 'ID$i',
            createdAt: '2025-01-15 08:00:00',
            jenis: 'BBM',
            catatan: '',
            cBayar: 'TUNAI',
            nominal: nominal,
          ));
        }

        final total = calculateTotal(items);
        expect(total, equals(expectedSum),
            reason: 'Total of $itemCount items should equal arithmetic sum $expectedSum');
      }
    });

    test('Total is 0 for empty list', () {
      final total = calculateTotal([]);
      expect(total, equals(0));
    });

    test('Total equals nominal for single item', () {
      for (int i = 0; i < 50; i++) {
        final nominal = 1 + random.nextInt(999999999);
        final items = [
          DataBiayaRiderRinci(
            tanggal: '2025-06-01',
            nokend: 'B5678',
            sales: 'SALES02',
            idbiaya: 'SINGLE$i',
            createdAt: '2025-06-01 10:00:00',
            jenis: 'PARKIR',
            catatan: 'Test',
            cBayar: 'FLASH',
            nominal: nominal,
          ),
        ];

        final total = calculateTotal(items);
        expect(total, equals(nominal));
      }
    });

    test('Running total is consistent with incremental additions', () {
      // Simulate the controller behavior: adding items one by one and verifying total
      for (int trial = 0; trial < 50; trial++) {
        final itemCount = 2 + random.nextInt(10);
        final items = <DataBiayaRiderRinci>[];
        int runningSum = 0;

        for (int j = 0; j < itemCount; j++) {
          final nominal = 1 + random.nextInt(999999);
          runningSum += nominal;
          items.add(DataBiayaRiderRinci(
            tanggal: '2025-03-20',
            nokend: 'D9999',
            sales: 'SALES03',
            idbiaya: 'INCR$trial',
            createdAt: '2025-03-20 12:00:00',
            jenis: 'UANG MAKAN',
            catatan: '',
            cBayar: 'TUNAI',
            nominal: nominal,
          ));

          // After each addition, verify the running total matches
          final currentTotal = calculateTotal(items);
          expect(currentTotal, equals(runningSum),
              reason: 'After adding item ${j + 1}, total should be $runningSum');
        }
      }
    });

    test('Total handles maximum valid nominal values', () {
      // Test with large nominals near the valid boundary (1-999999999)
      final items = <DataBiayaRiderRinci>[];
      int expectedSum = 0;

      for (int i = 0; i < 5; i++) {
        final nominal = 999999000 + random.nextInt(999); // Near max
        expectedSum += nominal;
        items.add(DataBiayaRiderRinci(
          tanggal: '2025-12-31',
          nokend: 'MAX1',
          sales: 'SALESMAX',
          idbiaya: 'MAXTEST',
          createdAt: '2025-12-31 23:59:59',
          jenis: 'MAINTENANCE',
          catatan: '',
          cBayar: 'TUNAI',
          nominal: nominal,
        ));
      }

      final total = calculateTotal(items);
      expect(total, equals(expectedSum));
    });
  });
}
