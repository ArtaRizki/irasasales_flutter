import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../app/native_colors.dart';
import '../../../app/native_fonts.dart';
import '../payment_bottom_sheet_controller.dart';

/// Payment bottom sheet widget for Nota/SO checkout.
///
/// Displays dual payment method selection, split payment fields,
/// confirmation table (tableKonfirmasi), and mismatch detection UI.
///
/// Requirements: 3.1, 3.4, 3.5, 3.7
class PaymentBottomSheet extends StatelessWidget {
  /// Callback when user confirms payment.
  final VoidCallback? onConfirm;

  /// Callback when user dismisses without confirming.
  final VoidCallback? onDismiss;

  /// List of cart items for the confirmation table.
  /// Each item should contain: produk, qty, harga, jumlah, diskon.
  final List<Map<String, dynamic>> cartItems;

  /// Order header bruto total for mismatch comparison.
  final int orderHeaderBruto;

  /// Header discount amount for mismatch comparison.
  final double headerDiskon;

  /// List of available banks from tb_bank_cust.
  final List<String> bankList;

  const PaymentBottomSheet({
    super.key,
    this.onConfirm,
    this.onDismiss,
    this.cartItems = const [],
    this.orderHeaderBruto = 0,
    this.headerDiskon = 0,
    this.bankList = const [],
  });

  static const List<String> _paymentMethods = [
    'Tunai',
    'EDC',
    'Transfer',
    'QRIS',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PaymentBottomSheetController>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Handle bar ──────────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: NativeColors.hintGray,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Title ──────────────────────────────────────────
            Center(
              child: Text(
                'Pembayaran',
                style: NativeFonts.paymentTitle(),
              ),
            ),
            const SizedBox(height: 16),

            // ── Transaction Total ──────────────────────────────
            _buildTransactionTotal(controller),
            const SizedBox(height: 16),

            // ── Payment Method 1 ───────────────────────────────
            _buildPaymentMethodSection(
              controller: controller,
              label: 'Cara Bayar 1',
              methodObs: controller.paymentMethod1,
              amountObs: controller.amount1,
              methodIndex: 1,
            ),
            const SizedBox(height: 12),

            // ── Payment Method 2 ───────────────────────────────
            _buildPaymentMethodSection(
              controller: controller,
              label: 'Cara Bayar 2',
              methodObs: controller.paymentMethod2,
              amountObs: controller.amount2,
              methodIndex: 2,
            ),
            const SizedBox(height: 12),

            // ── Bank & Bukti (conditional) ─────────────────────
            Obx(() {
              final showBank = _needsBankField(
                controller.paymentMethod1.value,
                controller.paymentMethod2.value,
              );
              if (!showBank) return const SizedBox.shrink();
              return _buildBankSection(controller);
            }),

            // ── Remaining Balance ──────────────────────────────
            _buildRemainingBalance(controller),
            const SizedBox(height: 16),

            // ── Confirmation Table (tableKonfirmasi) ───────────
            _buildConfirmationTable(controller),
            const SizedBox(height: 12),

            // ── Mismatch Warning ───────────────────────────────
            Obx(() {
              if (controller.hasMismatchPembayaran.value) {
                return _buildMismatchWarning();
              }
              return const SizedBox.shrink();
            }),

            // ── Action Buttons ─────────────────────────────────
            const SizedBox(height: 16),
            _buildActionButtons(controller),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TRANSACTION TOTAL
  // ═══════════════════════════════════════════════════════════════

  Widget _buildTransactionTotal(PaymentBottomSheetController controller) {
    final rpFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Total Transaksi', style: NativeFonts.paymentLabel()),
            Obx(() => Text(
                  rpFormat.format(controller.transactionTotal.value),
                  style: NativeFonts.paymentTotal(),
                )),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PAYMENT METHOD SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildPaymentMethodSection({
    required PaymentBottomSheetController controller,
    required String label,
    required RxString methodObs,
    required RxInt amountObs,
    required int methodIndex,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: NativeFonts.paymentSection()),
        const SizedBox(height: 6),
        Row(
          children: [
            // Method dropdown
            Expanded(
              flex: 3,
              child: Obx(() => DropdownButtonFormField<String>(
                    style: NativeFonts.paymentValue(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.credit_card_rounded, size: 20),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: NativeColors.primary),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: NativeColors.primary),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: NativeColors.primary, width: 2),
                      ),
                    ),
                    // ignore: deprecated_member_use
                    value: methodObs.value.isEmpty ? null : methodObs.value,
                    hint: Text('Pilih metode', style: NativeFonts.paymentLabel()),
                    items: _paymentMethods
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (val) {
                      methodObs.value = val ?? '';
                      // Reset bank when switching away from EDC/Transfer
                      if (val == 'Tunai' || val == 'QRIS') {
                        if (methodIndex == 1 &&
                            controller.paymentMethod2.value != 'EDC' &&
                            controller.paymentMethod2.value != 'Transfer') {
                          controller.selectedBank.value = '';
                          controller.buktiRef.value = '';
                        }
                        if (methodIndex == 2 &&
                            controller.paymentMethod1.value != 'EDC' &&
                            controller.paymentMethod1.value != 'Transfer') {
                          controller.selectedBank.value = '';
                          controller.buktiRef.value = '';
                        }
                      }
                    },
                  )),
            ),
            const SizedBox(width: 8),
            // Amount field
            Expanded(
              flex: 2,
              child: TextFormField(
                keyboardType: TextInputType.number,
                style: NativeFonts.paymentValue(),
                decoration: InputDecoration(
                  hintText: 'Jumlah',
                  hintStyle: NativeFonts.paymentLabel(),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: NativeColors.primary),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: NativeColors.primary),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: NativeColors.primary, width: 2),
                  ),
                ),
                onChanged: (val) {
                  amountObs.value = int.tryParse(val) ?? 0;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BANK & BUKTI SECTION (shown for EDC/Transfer)
  // ═══════════════════════════════════════════════════════════════

  bool _needsBankField(String method1, String method2) {
    return method1 == 'EDC' ||
        method1 == 'Transfer' ||
        method2 == 'EDC' ||
        method2 == 'Transfer';
  }

  Widget _buildBankSection(PaymentBottomSheetController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DETAIL BANK', style: NativeFonts.paymentSection()),
        const SizedBox(height: 6),
        // Bank dropdown
        Obx(() => DropdownButtonFormField<String>(
              style: NativeFonts.paymentValue(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.account_balance_rounded, size: 20),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: NativeColors.primary),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: NativeColors.primary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      const BorderSide(color: NativeColors.primary, width: 2),
                ),
              ),
              // ignore: deprecated_member_use
              value: controller.selectedBank.value.isEmpty
                  ? null
                  : controller.selectedBank.value,
              hint: Text('Pilih Bank', style: NativeFonts.paymentLabel()),
              items: bankList
                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                  .toList(),
              onChanged: (val) {
                controller.selectedBank.value = val ?? '';
              },
            )),
        const SizedBox(height: 8),
        // Bukti reference field
        TextFormField(
          style: NativeFonts.paymentValue(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.receipt_long_rounded, size: 20),
            hintText: 'No. Bukti / Referensi',
            hintStyle: NativeFonts.paymentLabel(),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: NativeColors.primary),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: NativeColors.primary),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: NativeColors.primary, width: 2),
            ),
          ),
          onChanged: (val) {
            controller.buktiRef.value = val;
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // REMAINING BALANCE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildRemainingBalance(PaymentBottomSheetController controller) {
    final rpFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Obx(() {
      final remaining = controller.transactionTotal.value -
          controller.amount1.value -
          controller.amount2.value;
      final isBalanced = remaining == 0;

      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isBalanced
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isBalanced ? NativeColors.accent : Colors.orange,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sisa Pembayaran',
              style: NativeFonts.paymentLabel().copyWith(
                color: isBalanced ? NativeColors.accent : Colors.orange[800],
              ),
            ),
            Text(
              rpFormat.format(remaining),
              style: NativeFonts.paymentValueBold().copyWith(
                color: isBalanced ? NativeColors.accent : Colors.orange[800],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // CONFIRMATION TABLE (tableKonfirmasi)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildConfirmationTable(PaymentBottomSheetController controller) {
    final rpFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '',
      decimalDigits: 0,
    );

    // Calculate sums
    double sumJumlahDetail = 0;
    double sumDiskonDetail = 0;
    for (final item in cartItems) {
      sumJumlahDetail += (item['jumlah'] as num?)?.toDouble() ?? 0;
      sumDiskonDetail += (item['diskon'] as num?)?.toDouble() ?? 0;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('KONFIRMASI DETAIL', style: NativeFonts.paymentSection()),
        const SizedBox(height: 8),
        // Table header
        Container(
          decoration: BoxDecoration(
            color: NativeColors.primary.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: _buildTableHeaderRow(),
        ),
        // Table rows
        ...cartItems.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return Container(
            color: idx % 2 == 0 ? Colors.white : const Color(0xFFF5F5F5),
            child: _buildTableDataRow(item, rpFormat),
          );
        }),
        // Divider
        const Divider(height: 1, thickness: 1),
        // Total Rinci row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          color: const Color(0xFFE8F5E9),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Total Rinci',
                  style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  '',
                  style: NativeFonts.paymentValue().copyWith(fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  '',
                  style: NativeFonts.paymentValue().copyWith(fontSize: 11),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  rpFormat.format(sumJumlahDetail),
                  style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  rpFormat.format(sumDiskonDetail),
                  style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        // Total Header row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          color: const Color(0xFFFFF3E0),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Total Header',
                  style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  '',
                  style: NativeFonts.paymentValue().copyWith(fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  '',
                  style: NativeFonts.paymentValue().copyWith(fontSize: 11),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  rpFormat.format(orderHeaderBruto),
                  style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  rpFormat.format(headerDiskon),
                  style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTableHeaderRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text('Produk',
                style: NativeFonts.paymentValueBold().copyWith(fontSize: 11)),
          ),
          Expanded(
            flex: 1,
            child: Text('Qty',
                style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                textAlign: TextAlign.center),
          ),
          Expanded(
            flex: 1,
            child: Text('Harga',
                style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 2,
            child: Text('Jumlah',
                style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 1,
            child: Text('Diskon',
                style: NativeFonts.paymentValueBold().copyWith(fontSize: 11),
                textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildTableDataRow(Map<String, dynamic> item, NumberFormat rpFormat) {
    final produk = item['produk']?.toString() ?? '-';
    final qty = item['qty'] ?? 0;
    final harga = (item['harga'] as num?)?.toDouble() ?? 0;
    final jumlah = (item['jumlah'] as num?)?.toDouble() ?? 0;
    final diskon = (item['diskon'] as num?)?.toDouble() ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              produk,
              style: NativeFonts.paymentValue().copyWith(fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '$qty',
              style: NativeFonts.paymentValue().copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              rpFormat.format(harga),
              style: NativeFonts.paymentValue().copyWith(fontSize: 11),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              rpFormat.format(jumlah),
              style: NativeFonts.paymentValue().copyWith(fontSize: 11),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              rpFormat.format(diskon),
              style: NativeFonts.paymentValue().copyWith(fontSize: 11),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // MISMATCH WARNING
  // ═══════════════════════════════════════════════════════════════

  Widget _buildMismatchWarning() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Perhatian: Total detail tidak sesuai dengan total header. '
              'Periksa kembali item pesanan sebelum menyimpan.',
              style: NativeFonts.paymentLabel().copyWith(
                color: Colors.red.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ACTION BUTTONS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildActionButtons(PaymentBottomSheetController controller) {
    return Obx(() {
      final hasMismatch = controller.hasMismatchPembayaran.value;
      final isValid = controller.validateSplitPayment();
      final canConfirm = isValid && !hasMismatch;

      return Column(
        children: [
          // Simpan button
          SizedBox(
            width: double.infinity,
            child: Opacity(
              opacity: canConfirm ? 1.0 : 0.7,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: NativeColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  textStyle:
                      NativeFonts.paymentValue().copyWith(color: Colors.white),
                ),
                onPressed: canConfirm ? onConfirm : null,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Simpan'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Cetak Nota Harus Bayar button
          SizedBox(
            width: double.infinity,
            child: Opacity(
              opacity: canConfirm ? 1.0 : 0.7,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: NativeColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  textStyle:
                      NativeFonts.paymentValue().copyWith(color: Colors.white),
                ),
                onPressed: canConfirm ? onConfirm : null,
                icon: const Icon(Icons.print_rounded),
                label: const Text('Cetak Nota Harus Bayar'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Batal button (always active - dismiss without saving)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                side: const BorderSide(color: NativeColors.textSecondary),
                foregroundColor: NativeColors.textSecondary,
                textStyle: NativeFonts.paymentValue()
                    .copyWith(color: NativeColors.textSecondary),
              ),
              onPressed: onDismiss ?? () => Get.back(),
              icon: const Icon(Icons.close_rounded),
              label: const Text('Batal'),
            ),
          ),
        ],
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // STATIC HELPER: Show the bottom sheet
  // ═══════════════════════════════════════════════════════════════

  /// Shows the payment bottom sheet as a modal.
  ///
  /// [cartItems]: List of items for confirmation table.
  /// [orderHeaderBruto]: The bruto total from the order header.
  /// [headerDiskon]: The discount from the order header.
  /// [bankList]: Available banks from tb_bank_cust.
  /// [transactionTotal]: The transaction total to be paid.
  /// [onConfirm]: Callback when payment is confirmed.
  /// [onDismiss]: Callback when sheet is dismissed without confirming.
  static void show({
    required List<Map<String, dynamic>> cartItems,
    required int orderHeaderBruto,
    required double headerDiskon,
    required List<String> bankList,
    required int transactionTotal,
    VoidCallback? onConfirm,
    VoidCallback? onDismiss,
  }) {
    // Reset and configure the controller
    final controller = Get.find<PaymentBottomSheetController>();
    controller.reset();
    controller.transactionTotal.value = transactionTotal;

    // Run mismatch validation
    controller.validateDetailVsHeader(
      cartItems,
      orderHeaderBruto,
      headerDiskon,
    );

    Get.bottomSheet(
      PaymentBottomSheet(
        onConfirm: onConfirm,
        onDismiss: onDismiss ?? () => Get.back(),
        cartItems: cartItems,
        orderHeaderBruto: orderHeaderBruto,
        headerDiskon: headerDiskon,
        bankList: bankList,
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
      isDismissible: true,
      enableDrag: true,
    ).then((_) {
      // If dismissed by swiping/tapping outside, trigger onDismiss
      if (onDismiss != null) {
        onDismiss();
      }
    });
  }
}
