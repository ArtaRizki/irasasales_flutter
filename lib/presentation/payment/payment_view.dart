import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'payment_controller.dart';
import '../../data/models/models.dart';
import '../../app/native_fonts.dart';
import '../../app/native_colors.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pembayaran Tagihan', style: NativeFonts.paymentTitle().copyWith(color: Colors.white)),
        centerTitle: true,
        backgroundColor: NativeColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        // Show saved payment details after successful save
        if (controller.savedPaymentDetails.value != null) {
          return _buildPaymentReceipt(context);
        }
        return _buildPaymentForm(context);
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PAYMENT FORM
  // ═══════════════════════════════════════════════════════════════

  Widget _buildPaymentForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Customer Selection ─────────────────────────────────────
          _buildCustomerCard(context),
          const SizedBox(height: 16),

          // ── Outstanding Balance ───────────────────────────────────
          Obx(() {
            if (controller.outstandingBalance.value > 0) {
              return Column(
                children: [
                  _buildOutstandingCard(context),
                  const SizedBox(height: 16),
                ],
              );
            }
            return const SizedBox.shrink();
          }),

          // ── Payment Details ───────────────────────────────────────
          _buildPaymentDetailsCard(context),
          const SizedBox(height: 16),

          // ── EDC Bank Details (conditional) ────────────────────────
          Obx(() {
            if (controller.paymentMethod.value == 'EDC') {
              return Column(
                children: [
                  _buildEdcDetailsCard(context),
                  const SizedBox(height: 16),
                ],
              );
            }
            return const SizedBox.shrink();
          }),

          // ── Save Button (primary: rounded, white text, 44dp min height) ──
          Obx(() => SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: NativeColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    textStyle: NativeFonts.paymentValue().copyWith(color: Colors.white),
                  ),
                  onPressed: controller.isLoading.value
                      ? null
                      : () => controller.savePayment(),
                  icon: controller.isLoading.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    controller.isLoading.value
                        ? 'Menyimpan...'
                        : 'Simpan Pembayaran',
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CUSTOMER',
              style: NativeFonts.paymentSection(),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final selected = controller.selectedCustomer.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  side: BorderSide(color: NativeColors.textSecondary),
                  foregroundColor: NativeColors.textSecondary,
                ),
                onPressed: () => _showCustomerSearchSheet(context),
                icon: const Icon(Icons.person_search_rounded),
                label: Text(
                  selected != null ? selected.nama : 'Pilih Customer...',
                  style: selected != null
                      ? NativeFonts.paymentValueBold()
                      : NativeFonts.paymentLabel(),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOutstandingCard(BuildContext context) {
    final rpFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sisa Tagihan',
                  style: NativeFonts.paymentLabel(),
                ),
                Obx(() => Text(
                      controller.nonota.value.isNotEmpty
                          ? 'Nota: ${controller.nonota.value}'
                          : '',
                      style: NativeFonts.paymentLabel(),
                    )),
              ],
            ),
            Obx(() => Text(
                  rpFormat.format(controller.outstandingBalance.value),
                  style: NativeFonts.paymentTotal(),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsCard(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DETAIL PEMBAYARAN',
              style: NativeFonts.paymentSection(),
            ),
            const SizedBox(height: 12),

            // Payment Amount
            Text('Jumlah Pembayaran', style: NativeFonts.paymentLabel()),
            const SizedBox(height: 4),
            TextFormField(
              keyboardType: TextInputType.number,
              style: NativeFonts.paymentValue(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.payments_rounded),
                hintText: 'Masukkan jumlah pembayaran',
                hintStyle: NativeFonts.paymentLabel(),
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
                  borderSide: const BorderSide(color: NativeColors.primary, width: 2),
                ),
              ),
              onChanged: (val) {
                controller.paymentAmount.value = int.tryParse(val) ?? 0;
              },
            ),
            const SizedBox(height: 16),

            // Payment Method
            Text('Metode Pembayaran', style: NativeFonts.paymentLabel()),
            const SizedBox(height: 4),
            Obx(() => DropdownButtonFormField<String>(
                  style: NativeFonts.paymentValue(),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.credit_card_rounded),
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
                      borderSide: const BorderSide(color: NativeColors.primary, width: 2),
                    ),
                  ),
                  // ignore: deprecated_member_use
                  value: controller.paymentMethod.value.isEmpty
                      ? null
                      : controller.paymentMethod.value,
                  items: const [
                    DropdownMenuItem(value: 'Tunai', child: Text('Tunai')),
                    DropdownMenuItem(value: 'EDC', child: Text('EDC')),
                    DropdownMenuItem(value: 'Transfer', child: Text('Transfer')),
                    DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                  ],
                  onChanged: (val) {
                    controller.paymentMethod.value = val ?? '';
                    // Reset EDC fields when method changes
                    if (val != 'EDC') {
                      controller.bankAccount.value = '';
                      controller.proofReference.value = '';
                    }
                  },
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildEdcDetailsCard(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DETAIL EDC',
              style: NativeFonts.paymentSection(),
            ),
            const SizedBox(height: 12),

            // Bank Account selection
            Text('Nama Bank', style: NativeFonts.paymentLabel()),
            const SizedBox(height: 4),
            Obx(() => DropdownButtonFormField<String>(
                  style: NativeFonts.paymentValue(),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.account_balance_rounded),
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
                      borderSide: const BorderSide(color: NativeColors.primary, width: 2),
                    ),
                  ),
                  // ignore: deprecated_member_use
                  value: controller.bankAccount.value.isEmpty
                      ? null
                      : controller.bankAccount.value,
                  items: controller.bankList
                      .map((bank) => DropdownMenuItem(
                            value: bank,
                            child: Text(bank),
                          ))
                      .toList(),
                  onChanged: (val) {
                    controller.bankAccount.value = val ?? '';
                  },
                )),
            const SizedBox(height: 12),

            // Proof of payment reference
            Text('Bukti Pembayaran (min 10 karakter)', style: NativeFonts.paymentLabel()),
            const SizedBox(height: 4),
            TextFormField(
              style: NativeFonts.paymentValue(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.receipt_long_rounded),
                hintText: 'No. referensi / bukti',
                hintStyle: NativeFonts.paymentLabel(),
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
                  borderSide: const BorderSide(color: NativeColors.primary, width: 2),
                ),
              ),
              onChanged: (val) {
                controller.proofReference.value = val;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PAYMENT RECEIPT (after save)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildPaymentReceipt(BuildContext context) {
    final details = controller.savedPaymentDetails.value!;
    final rpFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, size: 64, color: NativeColors.primary),
              const SizedBox(height: 12),
              Text(
                'Pembayaran Tersimpan',
                style: NativeFonts.paymentTitle().copyWith(color: NativeColors.primary),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Section label
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'DETAIL TRANSAKSI',
                  style: NativeFonts.paymentSection(),
                ),
              ),
              const SizedBox(height: 12),

              _buildReceiptRow('Customer', details['customer'] ?? ''),
              _buildReceiptRow('ID Customer', details['idcust'] ?? ''),
              _buildReceiptRow('Tanggal', details['date'] ?? ''),
              _buildReceiptRow(
                'Jumlah',
                rpFormat.format(details['amount'] ?? 0),
                isBold: true,
              ),
              _buildReceiptRow('Metode', details['method'] ?? ''),
              if ((details['bankRef'] ?? '').toString().isNotEmpty)
                _buildReceiptRow('Bank', details['bankRef'] ?? ''),
              if ((details['proofRef'] ?? '').toString().isNotEmpty)
                _buildReceiptRow('Bukti', details['proofRef'] ?? ''),
              if ((details['nonota'] ?? '').toString().isNotEmpty)
                _buildReceiptRow('No. Nota', details['nonota'] ?? ''),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Total section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Bayar', style: NativeFonts.paymentValueBold()),
                  Text(
                    rpFormat.format(details['amount'] ?? 0),
                    style: NativeFonts.paymentTotal(),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Back button (secondary: rounded outline, #5F6368 text, 44dp min height)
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
                    textStyle: NativeFonts.paymentValue().copyWith(color: NativeColors.textSecondary),
                  ),
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Kembali'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: NativeFonts.paymentLabel()),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: isBold
                  ? NativeFonts.paymentValueBold()
                  : NativeFonts.paymentValue(),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CUSTOMER SEARCH SHEET
  // ═══════════════════════════════════════════════════════════════

  void _showCustomerSearchSheet(BuildContext context) {
    final searchCtrl = TextEditingController();
    var filteredList = <CustomerModel>[].obs;
    filteredList.assignAll(controller.customerList);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Text(
              'Cari Customer',
              style: NativeFonts.paymentTitle(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: searchCtrl,
              style: NativeFonts.paymentValue(),
              decoration: InputDecoration(
                labelText: 'Ketik nama customer...',
                labelStyle: NativeFonts.paymentLabel(),
                prefixIcon: const Icon(Icons.search_rounded),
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
                  borderSide: const BorderSide(color: NativeColors.primary, width: 2),
                ),
              ),
              onChanged: (val) {
                filteredList.assignAll(controller.customerList
                    .where((c) =>
                        c.nama.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final c = filteredList[idx];
                      return ListTile(
                        title: Text(
                          c.nama,
                          style: NativeFonts.paymentValueBold(),
                        ),
                        subtitle: Text(
                          'ID: ${c.idCust} • Daerah: ${c.daerah}',
                          style: NativeFonts.paymentLabel(),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                        ),
                        onTap: () {
                          controller.onCustomerSelected(c);
                          Get.back();
                        },
                      );
                    },
                  )),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }
}
