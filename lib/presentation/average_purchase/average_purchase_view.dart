import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/models.dart';
import 'average_purchase_controller.dart';

/// View for the Average Purchase module.
///
/// Displays a daerah selector, customer selector (filtered by daerah),
/// a search button to fetch history, and a sortable data table showing
/// product ID, last purchase date, total qty, and avg qty.
///
/// Requirements: 16.1, 16.2, 16.3, 16.4, 16.5, 16.6
class AveragePurchaseView extends GetView<AveragePurchaseController> {
  const AveragePurchaseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rata-Rata Ambil'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildFilterSection(context),
          const Divider(height: 1),
          Expanded(child: _buildContent(context)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // FILTER SECTION (Requirement 16.1)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildFilterSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Daerah selector
          Obx(() => DropdownButtonFormField<String>(
                initialValue: controller.selectedDaerah.value.isEmpty
                    ? null
                    : controller.selectedDaerah.value,
                decoration: const InputDecoration(
                  labelText: 'Daerah',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: controller.daerahList.map((d) {
                  return DropdownMenuItem<String>(
                    value: d.daerah,
                    child: Text(d.daerah),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.onDaerahChanged(value);
                  }
                },
                hint: const Text('Pilih Daerah'),
              )),
          const SizedBox(height: 12),

          // Customer selector (filtered by daerah)
          Obx(() => DropdownButtonFormField<CustomerModel>(
                initialValue: controller.selectedCustomer.value,
                decoration: const InputDecoration(
                  labelText: 'Customer',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: controller.customerList.map((c) {
                  return DropdownMenuItem<CustomerModel>(
                    value: c,
                    child: Text(
                      c.nama,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: controller.onCustomerChanged,
                hint: const Text('Pilih Customer'),
                isExpanded: true,
              )),
          const SizedBox(height: 12),

          // Search button
          ElevatedButton.icon(
            onPressed: controller.fetchHistory,
            icon: const Icon(Icons.search),
            label: const Text('Cari'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CONTENT AREA
  // ═══════════════════════════════════════════════════════════════

  Widget _buildContent(BuildContext context) {
    return Obx(() {
      // Loading indicator (Requirement 16.3)
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      // Error message (Requirement 16.5)
      if (controller.errorMessage.value.isNotEmpty) {
        return _buildMessageState(
          context,
          icon: Icons.error_outline,
          message: controller.errorMessage.value,
          isError: true,
        );
      }

      // Empty data message (Requirement 16.4)
      if (controller.noDataMessage.value.isNotEmpty) {
        return _buildMessageState(
          context,
          icon: Icons.inbox_outlined,
          message: controller.noDataMessage.value,
          isError: false,
        );
      }

      // No data fetched yet
      if (controller.purchaseHistory.isEmpty) {
        return _buildMessageState(
          context,
          icon: Icons.analytics_outlined,
          message: 'Pilih daerah dan customer, lalu tekan Cari.',
          isError: false,
        );
      }

      // Data table (Requirements 16.2, 16.6)
      return _buildDataTable(context);
    });
  }

  Widget _buildMessageState(
    BuildContext context, {
    required IconData icon,
    required String message,
    required bool isError,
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
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isError ? cs.error : cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DATA TABLE (Requirement 16.2, 16.6)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildDataTable(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sort controls
          _buildSortControls(context),
          // Data rows
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              columns: const [
                DataColumn(label: Text('Produk ID')),
                DataColumn(label: Text('Tgl Terakhir')),
                DataColumn(label: Text('Total Qty'), numeric: true),
                DataColumn(label: Text('Rata-Rata'), numeric: true),
              ],
              rows: controller.purchaseHistory.map((item) {
                return DataRow(cells: [
                  DataCell(Text(item.idprod)),
                  DataCell(Text(item.lastDate)),
                  DataCell(Text(item.totalQty.toString())),
                  DataCell(Text(item.avgQty.toStringAsFixed(1))),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Sort controls for product ID and last purchase date.
  Widget _buildSortControls(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            'Urutkan:',
            style: TextStyle(
              color: cs.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Obx(() => _buildSortChip(
                context,
                label: 'Produk ID',
                field: 'idprod',
                isActive: controller.sortField.value == 'idprod',
                isAscending: controller.sortAscending.value,
              )),
          const SizedBox(width: 8),
          Obx(() => _buildSortChip(
                context,
                label: 'Tgl Terakhir',
                field: 'lastDate',
                isActive: controller.sortField.value == 'lastDate',
                isAscending: controller.sortAscending.value,
              )),
        ],
      ),
    );
  }

  Widget _buildSortChip(
    BuildContext context, {
    required String label,
    required String field,
    required bool isActive,
    required bool isAscending,
  }) {
    final cs = Theme.of(context).colorScheme;
    return ActionChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (isActive) ...[
            const SizedBox(width: 4),
            Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14,
            ),
          ],
        ],
      ),
      backgroundColor: isActive ? cs.primaryContainer : null,
      onPressed: () {
        if (isActive) {
          // Toggle direction
          controller.sortBy(field, !isAscending);
        } else {
          // New field, default ascending
          controller.sortBy(field, true);
        }
      },
    );
  }
}
