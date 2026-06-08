import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_table_header.dart';
import 'rider_cost_controller.dart';

/// View for the Rider Cost module using NativeEntryScaffold.
///
/// Displays rider operational cost entry with native-styled table,
/// summary footer, and action buttons.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 16.2, 16.3
class RiderCostView extends GetView<RiderCostController> {
  const RiderCostView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildMainView(context);
      }),
    );
  }

  Widget _buildMainView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Biaya Rider',
      scrollable: false,
      headingWidget: _buildHeadingSection(context),
      tableWidget: Expanded(child: _buildTableSection(context)),
      summaryWidget: _buildSummaryFooter(),
      buttonBar: _buildButtonBar(context),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HEADING SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildHeadingSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sales & date info
          Row(
            children: [
              Expanded(
                child: Obx(() => Text(
                      'Sales: ${controller.salesName.value}',
                      style: NativeFonts.summaryText(),
                    )),
              ),
              Obx(() => Text(
                    'No Kend: ${controller.nokend.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ],
          ),
          const SizedBox(height: 4),
          // Lock indicator
          Obx(() {
            if (controller.isLocked.value) {
              return Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(bottom: 4),
                color: const Color(0xFFFFCDD2),
                child: Row(
                  children: [
                    const Icon(Icons.lock, size: 14, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      'Dikunci: ${controller.lockTimestamp.value}',
                      style: NativeFonts.summaryText()
                          .copyWith(color: Colors.red),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          // Input form (only when not locked)
          Obx(() {
            if (controller.isLocked.value) return const SizedBox.shrink();
            return _buildInputForm(context);
          }),
        ],
      ),
    );
  }

  Widget _buildInputForm(BuildContext context) {
    return _AddCostItemForm(controller: controller);
  }

  // ═══════════════════════════════════════════════════════════════
  // TABLE SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildTableSection(BuildContext context) {
    return Column(
      children: [
        // Table header
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: NativeTableHeader(
            columns: const [
              TableColumnDef(title: 'No', width: 35),
              TableColumnDef(title: 'Jenis', width: 100),
              TableColumnDef(title: 'Nominal', width: 100),
              TableColumnDef(title: 'Bayar', width: 70),
              TableColumnDef(title: 'Catatan', width: 120),
              TableColumnDef(title: 'Hapus', width: 50),
            ],
          ),
        ),
        // Cost items list
        Expanded(
          child: Obx(() {
            if (controller.costItems.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada item biaya',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 475, // sum of column widths
                child: ListView.builder(
                  itemCount: controller.costItems.length,
                  itemBuilder: (context, index) {
                    final item = controller.costItems[index];
                    return Container(
                      color: index.isEven
                          ? Colors.white
                          : const Color(0xFFF5F5F5),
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
                            width: 100,
                            child: Text(
                              item.jenis,
                              style: NativeFonts.summaryText(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(
                            width: 100,
                            child: Text(
                              _formatNumber(item.nominal),
                              textAlign: TextAlign.right,
                              style: NativeFonts.summaryText(),
                            ),
                          ),
                          SizedBox(
                            width: 70,
                            child: Text(
                              item.cBayar,
                              textAlign: TextAlign.center,
                              style: NativeFonts.summaryText(),
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            child: Text(
                              item.catatan,
                              style: NativeFonts.summaryText(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(
                            width: 50,
                            child: controller.isLocked.value
                                ? const SizedBox.shrink()
                                : GestureDetector(
                                    onTap: () =>
                                        controller.removeCostItem(index),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SUMMARY FOOTER
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSummaryFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Obx(() => Row(
            children: [
              Text(
                'Jml Item: ${controller.costItems.length}',
                style: NativeFonts.summaryText(),
              ),
              const Spacer(),
              Text(
                'Total: Rp ${_formatNumber(controller.totalCost.value)}',
                style: NativeFonts.summaryText()
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          )),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BUTTON BAR
  // ═══════════════════════════════════════════════════════════════

  Widget _buildButtonBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: controller.isLocked.value ||
                        controller.costItems.isEmpty
                    ? null
                    : () => _confirmLock(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NativeColors.backgroundGray,
                  foregroundColor: NativeColors.textDark,
                ),
                child: const Text('Kunci'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: controller.costItems.isEmpty
                    ? null
                    : controller.saveCostEntry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: NativeColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Simpan'),
              ),
            ],
          )),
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

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cost Type & Payment Row
        Row(
          children: [
            Expanded(
              flex: 3,
              child: NativeSpinner<String>(
                items: RiderCostController.costTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                value: _selectedType,
                hint: 'Jenis Biaya',
                onChanged: (val) => setState(() => _selectedType = val),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 2,
              child: NativeSpinner<String>(
                items: RiderCostController.paymentMethods
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m),
                        ))
                    .toList(),
                value: _selectedPayment,
                hint: 'Bayar',
                onChanged: (val) =>
                    setState(() => _selectedPayment = val ?? 'TUNAI'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // Amount & Notes Row
        Row(
          children: [
            Expanded(
              child: NativeTextField(
                controller: _amountController,
                hint: 'Nominal (Rp)',
                keyboardType: TextInputType.number,
                maxLength: 9,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: NativeTextField(
                controller: _notesController,
                hint: 'Catatan',
                maxLength: 200,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // Add Button
        SizedBox(
          height: 34,
          child: ElevatedButton(
            onPressed: _onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tambah Item', style: TextStyle(fontSize: 13)),
          ),
        ),
      ],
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
