import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Property 11: Date range constraint for reports
///
/// Tests validateDateRange() logic:
/// - Validation accepts iff start ≤ end AND difference ≤ 2 months
/// - Validation rejects when start > end
/// - Validation rejects when difference > 2 months
///
/// **Validates: Requirements 12.3**

// ═══════════════════════════════════════════════════════════════════════════════
// Pure logic extracted from ReportController.validateDateRange()
//
// bool validateDateRange() {
//   if (startDate.value.isEmpty || endDate.value.isEmpty) return false;
//   try {
//     final start = DateTime.parse(startDate.value);
//     final end = DateTime.parse(endDate.value);
//     if (start.isAfter(end)) return false;
//     final maxEnd = DateTime(start.year, start.month + 2, start.day);
//     if (end.isAfter(maxEnd)) return false;
//     return true;
//   } catch (e) { return false; }
// }
// ═══════════════════════════════════════════════════════════════════════════════

/// Validates date range: start ≤ end AND difference ≤ 2 months.
/// Uses the same logic as ReportController.validateDateRange().
bool validateDateRange(String startDateStr, String endDateStr) {
  if (startDateStr.isEmpty || endDateStr.isEmpty) return false;

  try {
    final start = DateTime.parse(startDateStr);
    final end = DateTime.parse(endDateStr);

    // Start must not be after end
    if (start.isAfter(end)) return false;

    // Difference must not exceed 2 months
    // Calculate by adding 2 months to start and checking end is not after
    final maxEnd = DateTime(start.year, start.month + 2, start.day);
    if (end.isAfter(maxEnd)) return false;

    return true;
  } catch (e) {
    return false;
  }
}

/// Helper to format DateTime as yyyy-MM-dd string.
String formatDate(DateTime dt) {
  return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}

void main() {
  final random = Random(42); // Deterministic seed for reproducibility

  /// Generate a random valid date between 2020 and 2030.
  DateTime randomDate() {
    final year = 2020 + random.nextInt(10);
    final month = 1 + random.nextInt(12);
    final day = 1 + random.nextInt(28); // Avoid month-end edge issues
    return DateTime(year, month, day);
  }

  group('Property 11 — Date range constraint for reports', () {
    test('Accepts when start == end (same day)', () {
      for (int i = 0; i < 50; i++) {
        final date = randomDate();
        final dateStr = formatDate(date);

        final result = validateDateRange(dateStr, dateStr);
        expect(result, isTrue,
            reason: 'Same start and end date ($dateStr) should be accepted');
      }
    });

    test('Accepts when start < end and difference ≤ 2 months', () {
      for (int i = 0; i < 100; i++) {
        final start = randomDate();
        // Add 0 to 60 days (within ~2 months)
        final daysToAdd = random.nextInt(50); // Safe to stay within 2 months
        final end = start.add(Duration(days: daysToAdd));

        final startStr = formatDate(start);
        final endStr = formatDate(end);

        // Only expect true if end is within 2 months of start
        final maxEnd = DateTime(start.year, start.month + 2, start.day);
        final shouldPass = !end.isAfter(maxEnd);

        final result = validateDateRange(startStr, endStr);
        expect(result, equals(shouldPass),
            reason: 'Start=$startStr, End=$endStr, maxEnd=${formatDate(maxEnd)}');
      }
    });

    test('Rejects when start > end', () {
      for (int i = 0; i < 100; i++) {
        final start = randomDate();
        // Subtract 1 to 365 days to make end < start
        final daysToSubtract = 1 + random.nextInt(365);
        final end = start.subtract(Duration(days: daysToSubtract));

        final startStr = formatDate(start);
        final endStr = formatDate(end);

        final result = validateDateRange(startStr, endStr);
        expect(result, isFalse,
            reason: 'Start ($startStr) > End ($endStr) should be rejected');
      }
    });

    test('Rejects when difference > 2 months', () {
      for (int i = 0; i < 100; i++) {
        final start = randomDate();
        // Add 3 to 12 months worth of days (guaranteed > 2 months)
        final monthsToAdd = 3 + random.nextInt(9); // 3 to 11 months
        final end = DateTime(start.year, start.month + monthsToAdd, start.day);

        final startStr = formatDate(start);
        final endStr = formatDate(end);

        final result = validateDateRange(startStr, endStr);
        expect(result, isFalse,
            reason: 'Difference of $monthsToAdd months ($startStr to $endStr) should be rejected');
      }
    });

    test('Rejects empty start or end dates', () {
      expect(validateDateRange('', '2025-06-01'), isFalse);
      expect(validateDateRange('2025-06-01', ''), isFalse);
      expect(validateDateRange('', ''), isFalse);
    });

    test('Rejects invalid date strings', () {
      expect(validateDateRange('not-a-date', '2025-06-01'), isFalse);
      expect(validateDateRange('2025-06-01', 'invalid'), isFalse);
      expect(validateDateRange('2025-13-01', '2025-06-01'), isFalse);
    });

    test('Boundary: exactly 2 months difference is accepted', () {
      // Test that end date exactly 2 months after start is OK
      final testCases = [
        ['2025-01-15', '2025-03-15'], // Jan 15 → Mar 15 = exactly 2 months
        ['2025-06-01', '2025-08-01'], // Jun 1 → Aug 1 = exactly 2 months
        ['2025-11-10', '2026-01-10'], // Nov 10 → Jan 10 = exactly 2 months
      ];

      for (final tc in testCases) {
        final result = validateDateRange(tc[0], tc[1]);
        expect(result, isTrue,
            reason: 'Exactly 2 months (${tc[0]} to ${tc[1]}) should be accepted');
      }
    });

    test('Boundary: one day past 2 months is rejected', () {
      final testCases = [
        ['2025-01-15', '2025-03-16'], // Jan 15 → Mar 16 = 2 months + 1 day
        ['2025-06-01', '2025-08-02'], // Jun 1 → Aug 2 = 2 months + 1 day
        ['2025-11-10', '2026-01-11'], // Nov 10 → Jan 11 = 2 months + 1 day
      ];

      for (final tc in testCases) {
        final result = validateDateRange(tc[0], tc[1]);
        expect(result, isFalse,
            reason: 'One day past 2 months (${tc[0]} to ${tc[1]}) should be rejected');
      }
    });
  });
}
