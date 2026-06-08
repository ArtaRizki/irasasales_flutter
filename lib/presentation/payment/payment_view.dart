import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'payment_controller.dart';
import '../../data/models/models.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Tagihan'),
        centerTitle: true,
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
    final cs = Theme.of(context).colorScheme;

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

          // ── Save Button ───────────────────────────────────────────
          Obx(() => ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: cs.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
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
              )),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final selected = controller.selectedCustomer.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: cs.primary),
                ),
                onPressed: () => _showCustomerSearchSheet(context),
                icon: const Icon(Icons.person_search_rounded),
                label: Text(
                  selected != null ? selected.nama : 'Pilih Customer...',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight:
                        selected != null ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOutstandingCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final rpFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      elevation: 2,
      color: cs.secondaryContainer.withAlpha(80),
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
                  style: textTheme.bodyMedium?.copyWith(
                    color: cs.onSecondaryContainer,
                  ),
                ),
                Obx(() => Text(
                      controller.nonota.value.isNotEmpty
                          ? 'Nota: ${controller.nonota.value}'
                          : '',
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSecondaryContainer.withAlpha(180),
                      ),
                    )),
              ],
            ),
            Obx(() => Text(
                  rpFormat.format(controller.outstandingBalance.value),
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Pembayaran',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Payment Amount
            TextFormField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Pembayaran',
                prefixIcon: Icon(Icons.payments_rounded),
                hintText: 'Masukkan jumlah pembayaran',
              ),
              onChanged: (val) {
                controller.paymentAmount.value = int.tryParse(val) ?? 0;
              },
            ),
            const SizedBox(height: 16),

            // Payment Method
            Obx(() => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Metode Pembayaran',
                    prefixIcon: Icon(Icons.credit_card_rounded),
                  ),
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
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail EDC',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Bank Account selection
            Obx(() => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Nama Bank',
                    prefixIcon: Icon(Icons.account_balance_rounded),
                  ),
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
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Bukti Pembayaran (min 10 karakter)',
                prefixIcon: Icon(Icons.receipt_long_rounded),
                hintText: 'No. referensi / bukti',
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
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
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
              Icon(Icons.check_circle_rounded, size: 64, color: cs.primary),
              const SizedBox(height: 12),
              Text(
                'Pembayaran Tersimpan',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              _buildReceiptRow('Customer', details['customer'] ?? ''),
              _buildReceiptRow('ID Customer', details['idcust'] ?? ''),
              _buildReceiptRow('Tanggal', details['date'] ?? ''),
              _buildReceiptRow(
                'Jumlah',
                rpFormat.format(details['amount'] ?? 0),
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

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: cs.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w400),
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

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Text(
              'Cari Customer',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Ketik nama customer...',
                prefixIcon: Icon(Icons.search_rounded),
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
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('ID: ${c.idCust} • Daerah: ${c.daerah}'),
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
