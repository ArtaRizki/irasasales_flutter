import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'report_controller.dart';

/// View for the Report module.
///
/// Provides tabbed interface for Points report and Sales Order report,
/// with date range filter, area filter, and customer sub-filter.
///
/// Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7
class ReportView extends GetView<ReportController> {
  const ReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laporan'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Poin'),
              Tab(text: 'Sales Order'),
            ],
          ),
        ),
        body: Column(
          children: [
            _buildFilterSection(context),
            Expanded(
              child: TabBarView(
                children: [
                  _buildPointsTab(context),
                  _buildOrderTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // FILTER SECTION (Requirements 12.3, 12.4)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildFilterSection(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date range row
            Row(
              children: [
                Expanded(child: _buildDateField(context, 'Dari', true)),
                const SizedBox(width: 8),
                Expanded(child: _buildDateField(context, 'Sampai', false)),
              ],
            ),
            const SizedBox(height: 8),

            // Area dropdown (Requirement 12.4)
            Obx(() => DropdownButtonFormField<String>(
                  initialValue: controller.selectedDaerah.value.isEmpty
                      ? null
                      : controller.selectedDaerah.value,
                  decoration: InputDecoration(
                    labelText: 'Daerah',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem<String>(
                      value: '',
                      child: Text('Semua Daerah'),
                    ),
                    ...controller.daerahList.map((d) => DropdownMenuItem<String>(
                          value: d.daerah,
                          child: Text(d.daerah),
                        )),
                  ],
                  onChanged: (value) {
                    controller.onDaerahChanged(value ?? '');
                  },
                )),
            const SizedBox(height: 8),

            // Customer sub-filter (Requirement 12.4)
            Obx(() {
              if (controller.selectedDaerah.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return DropdownButtonFormField<String>(
                initialValue: controller.selectedCustomer.value.isEmpty
                    ? null
                    : controller.selectedCustomer.value,
                decoration: InputDecoration(
                  labelText: 'Customer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  isDense: true,
                ),
                isExpanded: true,
                items: [
                  const DropdownMenuItem<String>(
                    value: '',
                    child: Text('Semua Customer'),
                  ),
                  ...controller.customerList.map((c) => DropdownMenuItem<String>(
                        value: c.idCust,
                        child: Text(c.nama),
                      )),
                ],
                onChanged: (value) {
                  controller.onCustomerChanged(value ?? '');
                },
              );
            }),
            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.loadPointsReport,
                    icon: const Icon(Icons.star_outline, size: 18),
                    label: const Text('Cari Poin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.loadOrderReport,
                    icon: const Icon(Icons.list_alt, size: 18),
                    label: const Text('Cari SO'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.secondary,
                      foregroundColor: cs.onSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(BuildContext context, String label, bool isStart) {
    return Obx(() {
      final dateValue = isStart
          ? controller.startDate.value
          : controller.endDate.value;

      return InkWell(
        onTap: () => _selectDate(context, isStart),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            isDense: true,
            suffixIcon: const Icon(Icons.calendar_today, size: 16),
          ),
          child: Text(
            dateValue.isNotEmpty ? dateValue : '-',
            style: const TextStyle(fontSize: 13),
          ),
        ),
      );
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final now = DateTime.now();
    final initial = isStart
        ? (controller.startDate.value.isNotEmpty
            ? DateTime.tryParse(controller.startDate.value) ?? now
            : now)
        : (controller.endDate.value.isNotEmpty
            ? DateTime.tryParse(controller.endDate.value) ?? now
            : now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: now,
    );

    if (picked != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      if (isStart) {
        controller.setStartDate(formatted);
      } else {
        controller.setEndDate(formatted);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // POINTS TAB (Requirement 12.1)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildPointsTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return _buildMessageState(
          context,
          Icons.error_outline,
          controller.errorMessage.value,
          isError: true,
        );
      }

      if (controller.noDataMessage.value.isNotEmpty &&
          controller.pointEntries.isEmpty) {
        return _buildMessageState(
          context,
          Icons.info_outline,
          controller.noDataMessage.value,
        );
      }

      if (controller.pointEntries.isEmpty) {
        return _buildMessageState(
          context,
          Icons.assessment_outlined,
          'Pilih filter dan tekan "Cari Poin" untuk melihat laporan.',
        );
      }

      return _buildPointsList(context);
    });
  }

  Widget _buildPointsList(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: controller.pointEntries.length,
      itemBuilder: (context, index) {
        final entry = controller.pointEntries[index];
        final daerah = entry['daerah']?.toString() ?? '';
        final customer = entry['customer']?.toString() ?? '';
        final tanggal = entry['tanggal']?.toString() ?? '';
        final produk = entry['produk']?.toString() ?? '';
        final qtyDus = entry['qty_dus']?.toString() ?? '0';
        final qtyPcs = entry['qty_pcs']?.toString() ?? '0';
        final poin = entry['poin']?.toString() ?? '0';

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        customer,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$poin poin',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  produk,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildChip(daerah, Icons.location_on_outlined, cs),
                    const SizedBox(width: 8),
                    _buildChip(tanggal, Icons.calendar_today, cs),
                    const Spacer(),
                    Text(
                      'Dus: $qtyDus | Pcs: $qtyPcs',
                      style: TextStyle(fontSize: 11, color: cs.outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ORDER TAB (Requirement 12.2)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildOrderTab(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return _buildMessageState(
          context,
          Icons.error_outline,
          controller.errorMessage.value,
          isError: true,
        );
      }

      if (controller.noDataMessage.value.isNotEmpty &&
          controller.orderEntries.isEmpty) {
        return _buildMessageState(
          context,
          Icons.info_outline,
          controller.noDataMessage.value,
        );
      }

      if (controller.orderEntries.isEmpty) {
        return _buildMessageState(
          context,
          Icons.list_alt_outlined,
          'Pilih filter dan tekan "Cari SO" untuk melihat laporan.',
        );
      }

      return _buildOrderList(context);
    });
  }

  Widget _buildOrderList(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: controller.orderEntries.length,
      itemBuilder: (context, index) {
        final entry = controller.orderEntries[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: nota number + status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.nonota,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    _buildStatusBadge(entry.statusKirim, cs),
                  ],
                ),
                const SizedBox(height: 4),

                // Customer + area
                Text(
                  '${entry.customer} • ${entry.daerah}',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 4),

                // Product
                Text(
                  entry.produk,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),

                // Detail row
                Row(
                  children: [
                    _buildInfoItem('Qty', '${entry.qty}', cs),
                    _buildInfoItem(
                        'Harga', _formatCurrency(entry.harga), cs),
                    _buildInfoItem('Poin', '${entry.poin}', cs),
                  ],
                ),
                const SizedBox(height: 4),

                // Dates + vehicle row
                Row(
                  children: [
                    Text(
                      'Order: ${entry.tanggal}',
                      style: TextStyle(fontSize: 11, color: cs.outline),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Kirim: ${entry.tglKirim}',
                      style: TextStyle(fontSize: 11, color: cs.outline),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (entry.nokend.isNotEmpty)
                      Text(
                        'Kend: ${entry.nokend}',
                        style: TextStyle(fontSize: 11, color: cs.outline),
                      ),
                    const Spacer(),
                    if (entry.delnote.isNotEmpty)
                      Text(
                        'Delnote: ${entry.delnote}',
                        style: TextStyle(fontSize: 11, color: cs.outline),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildMessageState(
    BuildContext context,
    IconData icon,
    String message, {
    bool isError = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: isError ? cs.error : cs.outline,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isError ? cs.error : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String text, IconData icon, ColorScheme cs) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: cs.outline),
        const SizedBox(width: 2),
        Text(
          text,
          style: TextStyle(fontSize: 11, color: cs.outline),
        ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: cs.outline)),
          Text(value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, ColorScheme cs) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'terkirim':
      case 'delivered':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      case 'proses':
      case 'pending':
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.isNotEmpty ? status : '-',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  String _formatCurrency(int amount) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return 'Rp ${formatter.format(amount)}';
  }
}
