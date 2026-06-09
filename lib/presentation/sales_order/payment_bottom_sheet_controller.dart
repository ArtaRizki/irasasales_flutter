import 'package:get/get.dart';

/// Controller for the Payment Bottom Sheet during Nota/SO checkout.
///
/// Manages dual payment method selection, split payment validation,
/// and detail-vs-header mismatch detection before confirming payment.
///
/// Requirements: 3.2, 3.3, 3.5, 3.6
class PaymentBottomSheetController extends GetxController {
  // ── Payment method selection ──────────────────────────────────
  var paymentMethod1 = ''.obs;
  var paymentMethod2 = ''.obs;

  // ── Payment amounts ───────────────────────────────────────────
  var amount1 = 0.obs;
  var amount2 = 0.obs;

  // ── Bank / reference fields ───────────────────────────────────
  var selectedBank = ''.obs;
  var buktiRef = ''.obs;

  // ── Transaction total (set externally before showing sheet) ───
  var transactionTotal = 0.obs;

  // ── Mismatch detection flag (controls button enable/disable) ──
  var hasMismatchPembayaran = false.obs;

  // ═══════════════════════════════════════════════════════════════
  // SPLIT PAYMENT VALIDATION
  // ═══════════════════════════════════════════════════════════════

  /// Validates that the sum of both payment amounts equals the
  /// transaction total.
  ///
  /// Returns true when the split is valid (sum == total).
  /// Confirmation SHALL be blocked when the sum does not match.
  ///
  /// Requirement 3.3: dual payment sum must equal transaction total.
  bool validateSplitPayment() {
    final sum = amount1.value + amount2.value;
    return sum == transactionTotal.value;
  }

  // ═══════════════════════════════════════════════════════════════
  // PAYMENT DATA OUTPUT
  // ═══════════════════════════════════════════════════════════════

  /// Returns structured payment data for order save.
  ///
  /// Requirement 3.6: save payment method details alongside order record.
  Map<String, dynamic> getPaymentData() {
    return {
      'cara_bayar_1': paymentMethod1.value,
      'cara_bayar_2': paymentMethod2.value,
      'amount_1': amount1.value,
      'amount_2': amount2.value,
      'bank': selectedBank.value,
      'bukti': buktiRef.value,
      'total': transactionTotal.value,
    };
  }

  // ═══════════════════════════════════════════════════════════════
  // DETAIL VS HEADER VALIDATION
  // ═══════════════════════════════════════════════════════════════

  /// Validates that per-item detail sums match order header totals.
  ///
  /// This replicates the native `tableKonfirmasi` behavior. Before
  /// confirming, the system compares per-item detail sums against
  /// order header bruto and header diskon.
  ///
  /// - [cartItems]: List of cart item maps, each containing at minimum:
  ///   - 'jumlah' (num): the item line total
  ///   - 'diskon' (num): the item discount amount
  ///   - 'qty' (num): the quantity
  ///   - 'harga' (num): the unit price
  /// - [orderHeaderBruto]: the bruto total from the order header
  /// - [headerDiskon]: the discount from the order header
  ///
  /// Returns true when a mismatch is detected (meaning payment should
  /// be blocked). Returns false when everything matches.
  ///
  /// Requirements 3.5, 3.6
  bool validateDetailVsHeader(
    List<Map<String, dynamic>> cartItems,
    int orderHeaderBruto,
    double headerDiskon,
  ) {
    // Calculate sum of all cart item jumlah values
    double sumJumlahDetail = 0;
    for (final item in cartItems) {
      final jumlah = (item['jumlah'] as num?)?.toDouble() ?? 0;
      sumJumlahDetail += jumlah;
    }

    // Calculate sum of all cart item diskon values
    double sumDiskonDetail = 0;
    for (final item in cartItems) {
      final diskon = (item['diskon'] as num?)?.toDouble() ?? 0;
      sumDiskonDetail += diskon;
    }

    // Compare sumJumlahDetail != orderHeaderBruto
    final bool mismatchJumlah =
        sumJumlahDetail.round() != orderHeaderBruto;

    // Compare with tolerance of 0.01 for rounding
    final bool mismatchDiskon =
        (sumDiskonDetail - headerDiskon).abs() > 0.01;

    // Detect per-row mismatch: individual item jumlah != qty × harga
    bool hasRowMismatch = false;
    for (final item in cartItems) {
      final qty = (item['qty'] as num?)?.toDouble() ?? 0;
      final harga = (item['harga'] as num?)?.toDouble() ?? 0;
      final jumlah = (item['jumlah'] as num?)?.toDouble() ?? 0;
      final expectedJumlah = qty * harga;

      if ((jumlah - expectedJumlah).abs() > 0.01) {
        hasRowMismatch = true;
        break;
      }
    }

    // Combined mismatch result
    final mismatch = mismatchJumlah || mismatchDiskon || hasRowMismatch;

    // Update observable flag for UI binding
    hasMismatchPembayaran.value = mismatch;

    return mismatch;
  }

  // ═══════════════════════════════════════════════════════════════
  // RESET
  // ═══════════════════════════════════════════════════════════════

  /// Resets all payment state (used when opening a new bottom sheet).
  void reset() {
    paymentMethod1.value = '';
    paymentMethod2.value = '';
    amount1.value = 0;
    amount2.value = 0;
    selectedBank.value = '';
    buktiRef.value = '';
    transactionTotal.value = 0;
    hasMismatchPembayaran.value = false;
  }
}
