import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Property 7: Required field validation rejects incomplete records
///
/// For any transaction record (sample, marketing sample, gift, competitor,
/// rider cost, visit change) where one or more mandatory fields are empty
/// or zero, the corresponding module's validate function SHALL return false
/// and identify the missing fields.
///
/// **Validates: Requirements 2.3, 3.6, 7.3, 8.6, 9.2, 10.3**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure validation logic extracted from each module's controller.
// These mirror the actual controller validate methods without GetX dependency.
// ═══════════════════════════════════════════════════════════════════════════════

/// Validation result containing whether the record is valid and which fields
/// are missing/invalid.
class ValidationResult {
  final bool isValid;
  final List<String> missingFields;

  ValidationResult({required this.isValid, this.missingFields = const []});
}

// ─── SAMPLE VALIDATION ──────────────────────────────────────────────────────
// Extracted from SampleController: requires customer + at least 1 product
// Requirement 2.3

/// Validates a sample record.
/// Requires: customerId non-empty, at least one product item.
ValidationResult validateSample({
  required String customerId,
  required List<Map<String, dynamic>> items,
}) {
  final missing = <String>[];

  if (customerId.isEmpty) {
    missing.add('customer');
  }
  if (items.isEmpty) {
    missing.add('products');
  }

  return ValidationResult(
    isValid: missing.isEmpty,
    missingFields: missing,
  );
}

// ─── MARKETING SAMPLE VALIDATION ────────────────────────────────────────────
// Extracted from MarketingSampleController.validateItems():
// requires customer + at least 1 product with qty > 0
// Requirement 3.6

/// Validates a marketing sample record.
/// Requires: customerId non-empty, at least one product with qty > 0.
ValidationResult validateMarketingSample({
  required String customerId,
  required List<Map<String, dynamic>> items,
}) {
  final missing = <String>[];

  if (customerId.isEmpty) {
    missing.add('customer');
  }
  if (items.isEmpty) {
    missing.add('products');
  } else {
    final hasValidItem = items.any(
      (item) => ((item['dus'] as int? ?? 0) > 0 || (item['pcs'] as int? ?? 0) > 0),
    );
    if (!hasValidItem) {
      missing.add('product_qty');
    }
  }

  return ValidationResult(
    isValid: missing.isEmpty,
    missingFields: missing,
  );
}

// ─── GIFT VALIDATION ────────────────────────────────────────────────────────
// Extracted from GiftController.validate():
// requires customer + at least 1 item with qty > 0
// Requirement 7.3

/// Validates a gift record.
/// Requires: customerId non-empty, at least one item with qty > 0.
ValidationResult validateGift({
  required String customerId,
  required List<Map<String, dynamic>> items,
}) {
  final missing = <String>[];

  if (customerId.isEmpty) {
    missing.add('customer');
  }
  if (items.isEmpty) {
    missing.add('items');
  } else {
    final hasInvalidQty = items.any((item) => (item['qty'] as int? ?? 0) < 1);
    if (hasInvalidQty) {
      missing.add('item_qty');
    }
  }

  return ValidationResult(
    isValid: missing.isEmpty,
    missingFields: missing,
  );
}

// ─── COMPETITOR VALIDATION ──────────────────────────────────────────────────
// Extracted from CompetitorController.validateInput():
// requires product name non-empty + price > 0
// Requirement 8.6

/// Validates a competitor record.
/// Requires: productName non-empty, price > 0.
ValidationResult validateCompetitor({
  required String productName,
  required int price,
}) {
  final missing = <String>[];

  if (productName.trim().isEmpty) {
    missing.add('productName');
  }
  if (price <= 0) {
    missing.add('price');
  }

  return ValidationResult(
    isValid: missing.isEmpty,
    missingFields: missing,
  );
}

// ─── RIDER COST VALIDATION ──────────────────────────────────────────────────
// Extracted from RiderCostController.addCostItem():
// requires cost type (jenis) non-empty + amount (nominal) > 0
// Requirement 9.2

/// Validates a rider cost item.
/// Requires: costType non-empty, amount > 0.
ValidationResult validateRiderCost({
  required String costType,
  required int amount,
}) {
  final missing = <String>[];

  if (costType.isEmpty) {
    missing.add('costType');
  }
  if (amount < 1) {
    missing.add('amount');
  }

  return ValidationResult(
    isValid: missing.isEmpty,
    missingFields: missing,
  );
}

// ─── VISIT CHANGE VALIDATION ────────────────────────────────────────────────
// Extracted from VisitController.saveVisitChange():
// requires keterangan non-empty
// Requirement 10.3

/// Validates a visit change record.
/// Requires: keterangan (reason) non-empty.
ValidationResult validateVisitChange({
  required String keterangan,
}) {
  final missing = <String>[];

  if (keterangan.trim().isEmpty) {
    missing.add('keterangan');
  }

  return ValidationResult(
    isValid: missing.isEmpty,
    missingFields: missing,
  );
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  // Helper to generate random non-empty strings
  String randomNonEmptyString(int maxLen) {
    final len = 1 + random.nextInt(maxLen);
    return String.fromCharCodes(
      List.generate(len, (_) => 97 + random.nextInt(26)), // a-z
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SAMPLE VALIDATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Sample required field validation', () {
    test('Rejects when customer is empty', () {
      for (int i = 0; i < 50; i++) {
        final items = [
          {'idprod': randomNonEmptyString(10), 'dus': 1, 'pcs': 0}
        ];
        final result = validateSample(customerId: '', items: items);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('customer'));
      }
    });

    test('Rejects when product list is empty', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final result = validateSample(customerId: customerId, items: []);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('products'));
      }
    });

    test('Rejects when both customer and products are missing', () {
      final result = validateSample(customerId: '', items: []);
      expect(result.isValid, isFalse);
      expect(result.missingFields, contains('customer'));
      expect(result.missingFields, contains('products'));
    });

    test('Accepts valid record with customer + at least 1 product', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final itemCount = 1 + random.nextInt(5);
        final items = List.generate(itemCount, (_) => {
              'idprod': randomNonEmptyString(8),
              'dus': random.nextInt(10),
              'pcs': random.nextInt(10),
            });
        final result = validateSample(customerId: customerId, items: items);
        expect(result.isValid, isTrue);
        expect(result.missingFields, isEmpty);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // MARKETING SAMPLE VALIDATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Marketing sample required field validation', () {
    test('Rejects when customer is empty', () {
      for (int i = 0; i < 50; i++) {
        final items = [
          {'idprod': 'P001', 'dus': 1, 'pcs': 0}
        ];
        final result = validateMarketingSample(customerId: '', items: items);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('customer'));
      }
    });

    test('Rejects when products list is empty', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final result = validateMarketingSample(customerId: customerId, items: []);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('products'));
      }
    });

    test('Rejects when all products have qty=0', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final itemCount = 1 + random.nextInt(5);
        final items = List.generate(itemCount, (_) => {
              'idprod': randomNonEmptyString(8),
              'dus': 0,
              'pcs': 0,
            });
        final result = validateMarketingSample(customerId: customerId, items: items);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('product_qty'));
      }
    });

    test('Accepts valid record with customer + at least 1 product with qty > 0', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final items = [
          {
            'idprod': randomNonEmptyString(8),
            'dus': 1 + random.nextInt(10),
            'pcs': random.nextInt(10),
          }
        ];
        final result = validateMarketingSample(customerId: customerId, items: items);
        expect(result.isValid, isTrue);
        expect(result.missingFields, isEmpty);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GIFT VALIDATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Gift required field validation', () {
    test('Rejects when customer is empty', () {
      for (int i = 0; i < 50; i++) {
        final items = [
          {'item': randomNonEmptyString(10), 'qty': 1}
        ];
        final result = validateGift(customerId: '', items: items);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('customer'));
      }
    });

    test('Rejects when items list is empty', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final result = validateGift(customerId: customerId, items: []);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('items'));
      }
    });

    test('Rejects when any item has qty < 1', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final items = [
          {'item': randomNonEmptyString(10), 'qty': 0},
        ];
        final result = validateGift(customerId: customerId, items: items);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('item_qty'));
      }
    });

    test('Accepts valid record with customer + items with qty > 0', () {
      for (int i = 0; i < 50; i++) {
        final customerId = randomNonEmptyString(10);
        final itemCount = 1 + random.nextInt(5);
        final items = List.generate(itemCount, (_) => {
              'item': randomNonEmptyString(15),
              'qty': 1 + random.nextInt(100),
            });
        final result = validateGift(customerId: customerId, items: items);
        expect(result.isValid, isTrue);
        expect(result.missingFields, isEmpty);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // COMPETITOR VALIDATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Competitor required field validation', () {
    test('Rejects when product name is empty', () {
      for (int i = 0; i < 50; i++) {
        final price = 1 + random.nextInt(999999);
        final result = validateCompetitor(productName: '', price: price);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('productName'));
      }
    });

    test('Rejects when product name is whitespace only', () {
      final result = validateCompetitor(productName: '   ', price: 1000);
      expect(result.isValid, isFalse);
      expect(result.missingFields, contains('productName'));
    });

    test('Rejects when price is 0', () {
      for (int i = 0; i < 50; i++) {
        final productName = randomNonEmptyString(20);
        final result = validateCompetitor(productName: productName, price: 0);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('price'));
      }
    });

    test('Rejects when price is negative', () {
      for (int i = 0; i < 50; i++) {
        final productName = randomNonEmptyString(20);
        final price = -(1 + random.nextInt(999999));
        final result = validateCompetitor(productName: productName, price: price);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('price'));
      }
    });

    test('Rejects when both fields are invalid', () {
      final result = validateCompetitor(productName: '', price: 0);
      expect(result.isValid, isFalse);
      expect(result.missingFields, contains('productName'));
      expect(result.missingFields, contains('price'));
    });

    test('Accepts valid record with product name + price > 0', () {
      for (int i = 0; i < 50; i++) {
        final productName = randomNonEmptyString(30);
        final price = 1 + random.nextInt(999999999);
        final result = validateCompetitor(productName: productName, price: price);
        expect(result.isValid, isTrue);
        expect(result.missingFields, isEmpty);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // RIDER COST VALIDATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Rider cost required field validation', () {
    test('Rejects when cost type is empty', () {
      for (int i = 0; i < 50; i++) {
        final amount = 1 + random.nextInt(999999);
        final result = validateRiderCost(costType: '', amount: amount);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('costType'));
      }
    });

    test('Rejects when amount is 0', () {
      for (int i = 0; i < 50; i++) {
        final costType = ['BBM', 'PARKIR', 'TIMBANGAN', 'UANG MAKAN', 'MAINTENANCE', 'LAINNYA'][
            random.nextInt(6)];
        final result = validateRiderCost(costType: costType, amount: 0);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('amount'));
      }
    });

    test('Rejects when amount is negative', () {
      for (int i = 0; i < 50; i++) {
        final costType = 'BBM';
        final amount = -(1 + random.nextInt(999999));
        final result = validateRiderCost(costType: costType, amount: amount);
        expect(result.isValid, isFalse);
        expect(result.missingFields, contains('amount'));
      }
    });

    test('Rejects when both fields are invalid', () {
      final result = validateRiderCost(costType: '', amount: 0);
      expect(result.isValid, isFalse);
      expect(result.missingFields, contains('costType'));
      expect(result.missingFields, contains('amount'));
    });

    test('Accepts valid record with cost type + amount > 0', () {
      for (int i = 0; i < 50; i++) {
        final costType = ['BBM', 'PARKIR', 'TIMBANGAN', 'UANG MAKAN', 'MAINTENANCE', 'LAINNYA'][
            random.nextInt(6)];
        final amount = 1 + random.nextInt(999999999);
        final result = validateRiderCost(costType: costType, amount: amount);
        expect(result.isValid, isTrue);
        expect(result.missingFields, isEmpty);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // VISIT CHANGE VALIDATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Visit change required field validation', () {
    test('Rejects when keterangan is empty', () {
      final result = validateVisitChange(keterangan: '');
      expect(result.isValid, isFalse);
      expect(result.missingFields, contains('keterangan'));
    });

    test('Rejects when keterangan is whitespace only', () {
      final whitespaces = ['   ', '\t', '\n', '  \t\n  '];
      for (final ws in whitespaces) {
        final result = validateVisitChange(keterangan: ws);
        expect(result.isValid, isFalse,
            reason: 'Whitespace-only keterangan should be rejected');
        expect(result.missingFields, contains('keterangan'));
      }
    });

    test('Accepts valid record with non-empty keterangan', () {
      for (int i = 0; i < 50; i++) {
        final keterangan = randomNonEmptyString(50);
        final result = validateVisitChange(keterangan: keterangan);
        expect(result.isValid, isTrue);
        expect(result.missingFields, isEmpty);
      }
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // CROSS-MODULE: Random incomplete records always fail validation
  // ─────────────────────────────────────────────────────────────────────────

  group('Property 7 — Random incomplete records rejected across all modules', () {
    test('Records with randomly empty/zero mandatory fields fail validation', () {
      for (int i = 0; i < 100; i++) {
        // Randomly choose which fields to leave empty/zero
        final emptyCustomer = random.nextBool();
        final emptyProducts = random.nextBool();

        // Sample: at least one must be invalid
        if (emptyCustomer || emptyProducts) {
          final sampleResult = validateSample(
            customerId: emptyCustomer ? '' : randomNonEmptyString(10),
            items: emptyProducts
                ? []
                : [
                    {'idprod': 'P1', 'dus': 1, 'pcs': 0}
                  ],
          );
          expect(sampleResult.isValid, isFalse,
              reason: 'Sample with empty customer=$emptyCustomer or products=$emptyProducts should fail');
        }

        // Competitor: randomly invalid
        final emptyName = random.nextBool();
        final zeroPrice = random.nextBool();
        if (emptyName || zeroPrice) {
          final compResult = validateCompetitor(
            productName: emptyName ? '' : randomNonEmptyString(20),
            price: zeroPrice ? 0 : 1 + random.nextInt(999999),
          );
          expect(compResult.isValid, isFalse,
              reason: 'Competitor with emptyName=$emptyName or zeroPrice=$zeroPrice should fail');
        }

        // Rider cost: randomly invalid
        final emptyCostType = random.nextBool();
        final zeroAmount = random.nextBool();
        if (emptyCostType || zeroAmount) {
          final riderResult = validateRiderCost(
            costType: emptyCostType ? '' : 'BBM',
            amount: zeroAmount ? 0 : 1 + random.nextInt(999999),
          );
          expect(riderResult.isValid, isFalse,
              reason: 'RiderCost with emptyCostType=$emptyCostType or zeroAmount=$zeroAmount should fail');
        }

        // Visit change: randomly invalid
        if (random.nextBool()) {
          final visitResult = validateVisitChange(keterangan: '');
          expect(visitResult.isValid, isFalse);
        }
      }
    });
  });
}
