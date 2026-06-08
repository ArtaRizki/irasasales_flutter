import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../data/models/models.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_table_header.dart';
import 'billing_controller.dart';

/// View for the Billing module using NativeEntryScaffold.
///
/// Displays outstanding invoices grouped by customer with native-styled
/// table headers and selection highlighting.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 16.2, 16.3
class BillingView extends GetView<BillingController> {
  const BillingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Detail view when an invoice is selected
        if (controller.selectedInvoice.value != null) {
          return _buildInvoiceDetail(context, controller.selectedInvoice.value!);
        }

        return _buildMainView(context);
      }),
    );
  }

  Widget _buildMainView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Tagihan',
      scrollable: false,
      headingWidget: _buildHeadingSection(),
      tableWidget: Expanded(child: _buildTableSection()),
      summaryWidget: _buildSummaryFooter(),
      buttonBar: _buildButtonBar(),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HEADING SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildHeadingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          // Kelilingan info
          Expanded(
            child: Obx(() => Text(
                  'Rute: ${controller.kelilingan.value}',
                  style: NativeFonts.label(),
                )),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TABLE SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildTableSection() {
    return Column(
      children: [
        // Table header with horizontal scroll
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: NativeTableHeader(
            columns: const [
              TableColumnDef(title: 'No', width: 35),
              TableColumnDef(title: 'Customer', width: 120),
              TableColumnDef(title: 'No Nota', width: 100),
              TableColumnDef(title: 'Tgl Nota', width: 80),
              TableColumnDef(title: 'Tagihan', width: 100),
              TableColumnDef(title: 'Bayar', width: 100),
              TableColumnDef(title: 'Sisa', width: 100),
            ],
          ),
        ),
        // Invoice list
        Expanded(
          child: Obx(() {
            if (controller.invoiceList.isEmpty) {
              return Center(
                child: Text(
                  'Tidak ada tagihan outstanding',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 635, // sum of column widths
                child: Obx(() => ListView.builder(
                      itemCount: controller.invoiceList.length,
                      itemBuilder: (context, index) {
                        final invoice = controller.invoiceList[index];
                        return _buildInvoiceRow(index, invoice);
                      },
                    )),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildInvoiceRow(int index, DataTagihan invoice) {
    return Obx(() {
      final isSelected =
          controller.selectedInvoice.value?.nonota == invoice.nonota;
      return GestureDetector(
        onTap: () => controller.selectInvoice(invoice),
        child: Container(
          color: isSelected
              ? const Color(0xFFE8F5E9) // bg_key selection highlight
              : (index.isEven ? Colors.white : const Color(0xFFF5F5F5)),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 35,
                child: Text(
                  '${index + 1}',
                  textAlign: TextAlign.center,
                  style: NativeFonts.summaryText(),
                ),
              ),
              SizedBox(
                width: 120,
                child: Text(
                  invoice.customer,
                  style: NativeFonts.summaryText(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 100,
                child: Text(
                  invoice.nonota,
                  style: NativeFonts.summaryText(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 80,
                child: Text(
                  invoice.tglnota,
                  style: NativeFonts.summaryText(),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 100,
                child: Text(
                  _formatCurrency(invoice.jmlTagihan),
                  style: NativeFonts.summaryText(),
                  textAlign: TextAlign.right,
                ),
              ),
              SizedBox(
                width: 100,
                child: Text(
                  _formatCurrency(invoice.jmlBayar),
                  style: NativeFonts.summaryText(),
                  textAlign: TextAlign.right,
                ),
              ),
              SizedBox(
                width: 100,
                child: Text(
                  _formatCurrency(invoice.sisa),
                  style: NativeFonts.summaryText().copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // SUMMARY FOOTER
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSummaryFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Obx(() {
        final totalSisa = controller.invoiceList.fold<int>(
          0,
          (sum, inv) => sum + inv.sisa,
        );
        final jmlItem = controller.invoiceList.length;

        return Row(
          children: [
            Text('Jml Item: $jmlItem', style: NativeFonts.summaryText()),
            const Spacer(),
            Text(
              'Total Sisa: ${_formatCurrency(totalSisa)}',
              style: NativeFonts.summaryText()
                  .copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BUTTON BAR
  // ═══════════════════════════════════════════════════════════════

  Widget _buildButtonBar() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () {
              final invoice = controller.selectedInvoice.value;
              if (invoice != null) {
                controller.navigateToPayment(invoice);
              } else {
                Get.snackbar('Info', 'Pilih tagihan terlebih dahulu.');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Bayar'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => controller.loadOutstandingInvoices(),
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // INVOICE DETAIL (Full-screen)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildInvoiceDetail(BuildContext context, DataTagihan invoice) {
    final status = controller.getPaymentStatus(invoice);

    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Detail Tagihan',
      headingWidget: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('No. Nota', invoice.nonota),
            _buildDetailRow('Tanggal', invoice.tglnota),
            _buildDetailRow('Customer', invoice.customer),
            _buildDetailRow('Jumlah Tagihan', _formatCurrency(invoice.jmlTagihan)),
            _buildDetailRow('Sudah Dibayar', _formatCurrency(invoice.jmlBayar)),
            _buildDetailRow('Sisa', _formatCurrency(invoice.sisa)),
            _buildDetailRow('Status', status),
          ],
        ),
      ),
      buttonBar: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => controller.navigateToPayment(invoice),
              style: ElevatedButton.styleFrom(
                backgroundColor: NativeColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Bayar Tagihan'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => controller.clearSelection(),
              style: ElevatedButton.styleFrom(
                backgroundColor: NativeColors.backgroundGray,
                foregroundColor: NativeColors.textDark,
              ),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: NativeFonts.summaryText()),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: NativeFonts.summaryText()
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  String _formatCurrency(int amount) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return 'Rp ${formatter.format(amount)}';
  }
}
