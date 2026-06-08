import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/models/models.dart';
import 'billing_controller.dart';

/// View for the Billing module.
///
/// Displays outstanding invoices, invoice details, and recap view
/// grouped by customer and payment status. Provides empty state
/// when no invoices are available.
///
/// Requirements: 5.1, 5.2, 5.3, 5.4, 5.6
class BillingView extends GetView<BillingController> {
  const BillingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tagihan'),
        centerTitle: true,
        actions: [
          Obx(() => controller.selectedInvoice.value != null
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: controller.clearSelection,
                  tooltip: 'Kembali ke daftar',
                )
              : const SizedBox.shrink()),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Detail view when an invoice is selected
        if (controller.selectedInvoice.value != null) {
          return _buildInvoiceDetail(context, controller.selectedInvoice.value!);
        }

        // Empty state
        if (controller.invoiceList.isEmpty) {
          return _buildEmptyState(context);
        }

        // Main list / recap view
        return _buildInvoiceList(context);
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // EMPTY STATE (Requirement 5.6)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEmptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: cs.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak Ada Tagihan',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada tagihan yang belum dibayar untuk rute ini.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: controller.loadOutstandingInvoices,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // INVOICE LIST / RECAP (Requirements 5.1, 5.3)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildInvoiceList(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final grouped = controller.invoicesGroupedByCustomer;

    return RefreshIndicator(
      onRefresh: controller.loadOutstandingInvoices,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: grouped.length,
        itemBuilder: (context, index) {
          final customerName = grouped.keys.elementAt(index);
          final invoices = grouped[customerName]!;
          final customerTotal = invoices.fold<int>(0, (sum, inv) => sum + inv.sisa);

          return Card(
            elevation: 1,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: CircleAvatar(
                  backgroundColor: cs.primaryContainer,
                  child: Text(
                    customerName.isNotEmpty ? customerName[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  customerName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${invoices.length} nota • Total: ${_formatCurrency(customerTotal)}',
                  style: TextStyle(color: cs.outline, fontSize: 12),
                ),
                children: invoices.map((invoice) {
                  return _buildInvoiceItem(context, invoice);
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInvoiceItem(BuildContext context, DataTagihan invoice) {
    final cs = Theme.of(context).colorScheme;
    final status = controller.getPaymentStatus(invoice);
    final isPartial = invoice.jmlBayar > 0;

    return InkWell(
      onTap: () => controller.selectInvoice(invoice),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoice.nonota,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    invoice.tglnota,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.outline,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatCurrency(invoice.sisa),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: cs.error,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isPartial
                        ? Colors.orange.shade50
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: isPartial
                          ? Colors.orange.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: cs.outline, size: 20),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // INVOICE DETAIL (Requirement 5.2)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildInvoiceDetail(BuildContext context, DataTagihan invoice) {
    final cs = Theme.of(context).colorScheme;
    final status = controller.getPaymentStatus(invoice);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Invoice header card ─────────────────────────────────
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt, color: cs.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Detail Tagihan',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildDetailRow(context, 'No. Nota', invoice.nonota),
                  _buildDetailRow(context, 'Tanggal', invoice.tglnota),
                  _buildDetailRow(context, 'Customer', invoice.customer),
                  _buildDetailRow(
                    context,
                    'Jumlah Tagihan',
                    _formatCurrency(invoice.jmlTagihan),
                  ),
                  _buildDetailRow(
                    context,
                    'Sudah Dibayar',
                    _formatCurrency(invoice.jmlBayar),
                  ),
                  _buildDetailRow(
                    context,
                    'Sisa',
                    _formatCurrency(invoice.sisa),
                    valueColor: cs.error,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: invoice.jmlBayar > 0
                          ? Colors.orange.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Status: $status',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: invoice.jmlBayar > 0
                            ? Colors.orange.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Payment button ──────────────────────────────────────
          ElevatedButton.icon(
            onPressed: () => controller.navigateToPayment(invoice),
            icon: const Icon(Icons.payment),
            label: const Text(
              'Bayar Tagihan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Back to list button ─────────────────────────────────
          OutlinedButton.icon(
            onPressed: controller.clearSelection,
            icon: const Icon(Icons.list),
            label: const Text('Kembali ke Daftar'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.outline,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: valueColor,
              ),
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
