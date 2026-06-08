import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'rider_cost_controller.dart';

/// View for the Rider Cost module.
///
/// Displays a form to add cost items with type, amount, payment method, and notes.
/// Shows a list of all cost items with a running total.
/// Provides lock functionality and full-screen detail view.
///
/// Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7
class RiderCostView extends GetView<RiderCostController> {
  const RiderCostView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biaya Rider'),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
                onPressed: controller.isLocked.value
                    ? null
                    : () => _showDetailView(context),
                icon: const Icon(Icons.visibility),
                tooltip: 'Lihat Detail',
              )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            // ── Lock indicator ──────────────────────────────────
            if (controller.isLocked.value) _buildLockedBanner(context),

            // ── Input form ─────────────────────────────────────
            if (!controller.isLocked.value) _buildInputForm(context),

            // ── Cost items list ────────────────────────────────
            Expanded(child: _buildCostItemsList(context)),

            // ── Total & Actions ────────────────────────────────
            _buildBottomBar(context),
          ],
        );
      }),
    );
  }

  Widget _buildLockedBanner(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: cs.errorContainer,
      child: Row(
        children: [
          Icon(Icons.lock, size: 18, color: cs.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Entry dikunci pada ${controller.lockTimestamp.value}',
              style: TextStyle(color: cs.onErrorContainer, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputForm(BuildContext context) {
    return _AddCostItemForm(controller: controller);
  }

  Widget _buildCostItemsList(BuildContext context) {
    if (controller.costItems.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Belum ada item biaya',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: controller.costItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final item = controller.costItems[index];
        return Card(
          elevation: 1,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: _buildCostTypeIcon(item.jenis),
            title: Text(
              item.jenis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rp ${_formatNumber(item.nominal)} • ${item.cBayar}',
                  style: const TextStyle(fontSize: 13),
                ),
                if (item.catatan.isNotEmpty)
                  Text(
                    item.catatan,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
            trailing: controller.isLocked.value
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: Colors.red),
                    onPressed: () => controller.removeCostItem(index),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Total ──────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Biaya',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                'Rp ${_formatNumber(controller.totalCost.value)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Action Buttons ─────────────────────────────────
          Row(
            children: [
              // Lock Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.isLocked.value ||
                          controller.costItems.isEmpty
                      ? null
                      : () => _confirmLock(context),
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: const Text('Kunci'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Save Button
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: controller.costItems.isEmpty
                      ? null
                      : controller.saveCostEntry,
                  icon: const Icon(Icons.save, size: 18),
                  label: const Text('Simpan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helper Widgets ───────────────────────────────────────────────────────

  Widget _buildCostTypeIcon(String jenis) {
    IconData icon;
    Color color;
    switch (jenis) {
      case 'BBM':
        icon = Icons.local_gas_station;
        color = Colors.orange;
        break;
      case 'PARKIR':
        icon = Icons.local_parking;
        color = Colors.blue;
        break;
      case 'TIMBANGAN':
        icon = Icons.scale;
        color = Colors.green;
        break;
      case 'UANG MAKAN':
        icon = Icons.restaurant;
        color = Colors.red;
        break;
      case 'MAINTENANCE':
        icon = Icons.build;
        color = Colors.purple;
        break;
      default:
        icon = Icons.more_horiz;
        color = Colors.grey;
    }
    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.15),
      radius: 20,
      child: Icon(icon, color: color, size: 20),
    );
  }

  void _confirmLock(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kunci Entry'),
        content: const Text(
          'Setelah dikunci, entry tidak dapat diubah. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.lockEntry();
            },
            child: const Text('Kunci'),
          ),
        ],
      ),
    );
  }

  void _showDetailView(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _RiderCostDetailView(controller: controller),
      ),
    );
  }

  String _formatNumber(int number) {
    return NumberFormat('#,###', 'id_ID').format(number);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ADD COST ITEM FORM (Stateful for local form state)
// ═══════════════════════════════════════════════════════════════════════════════

class _AddCostItemForm extends StatefulWidget {
  final RiderCostController controller;

  const _AddCostItemForm({required this.controller});

  @override
  State<_AddCostItemForm> createState() => _AddCostItemFormState();
}

class _AddCostItemFormState extends State<_AddCostItemForm> {
  String? _selectedType;
  String _selectedPayment = 'TUNAI';
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Cost Type Dropdown ────────────────────────────
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Jenis Biaya',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: RiderCostController.costTypes
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(type, style: const TextStyle(fontSize: 14)),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _selectedType = val),
            ),
            const SizedBox(height: 10),

            // ── Amount & Payment Row ─────────────────────────
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Nominal (Rp)',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedPayment,
                    decoration: const InputDecoration(
                      labelText: 'Bayar',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    items: RiderCostController.paymentMethods
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text(m, style: const TextStyle(fontSize: 14)),
                            ))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedPayment = val ?? 'TUNAI'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Notes ────────────────────────────────────────
            TextFormField(
              controller: _notesController,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
            const SizedBox(height: 8),

            // ── Add Button ───────────────────────────────────
            SizedBox(
              height: 40,
              child: ElevatedButton.icon(
                onPressed: _onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAdd() {
    final nominal = int.tryParse(_amountController.text) ?? 0;
    widget.controller.addCostItem(
      _selectedType ?? '',
      nominal,
      _selectedPayment,
      _notesController.text.trim(),
    );

    // Clear form on success (if no error)
    if (widget.controller.errorMessage.value.isEmpty) {
      setState(() {
        _selectedType = null;
        _selectedPayment = 'TUNAI';
      });
      _amountController.clear();
      _notesController.clear();
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// FULL-SCREEN DETAIL VIEW
// ═══════════════════════════════════════════════════════════════════════════════

/// Full-screen detail view showing all line items with cost type, amount,
/// payment method, notes, and total.
///
/// Requirements: 9.7
class _RiderCostDetailView extends StatelessWidget {
  final RiderCostController controller;

  const _RiderCostDetailView({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Biaya Rider'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.costItems.isEmpty) {
          return const Center(
            child: Text('Tidak ada item biaya.'),
          );
        }

        return Column(
          children: [
            // ── Lock status ──────────────────────────────────
            if (controller.isLocked.value)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: cs.errorContainer,
                child: Row(
                  children: [
                    Icon(Icons.lock, size: 16, color: cs.error),
                    const SizedBox(width: 8),
                    Text(
                      'Dikunci: ${controller.lockTimestamp.value}',
                      style:
                          TextStyle(color: cs.onErrorContainer, fontSize: 12),
                    ),
                  ],
                ),
              ),

            // ── Items list ───────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: controller.costItems.length,
                itemBuilder: (context, index) {
                  final item = controller.costItems[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.jenis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Rp ${_formatNumber(item.nominal)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.payment,
                                  size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                item.cBayar,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          if (item.catatan.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.notes,
                                    size: 14, color: Colors.grey.shade600),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    item.catatan,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Total footer ─────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total (${controller.costItems.length} item)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    'Rp ${_formatNumber(controller.totalCost.value)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  String _formatNumber(int number) {
    return NumberFormat('#,###', 'id_ID').format(number);
  }
}
