import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_table_header.dart';
import '../shared/native_form_widgets.dart';
import 'gift_controller.dart';

/// View for the Gift (Hadiah Poin) module using NativeEntryScaffold.
///
/// Displays gift entry with customer selector, item list table, and
/// native-styled summary footer with action buttons.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 16.2, 16.3
class GiftView extends GetView<GiftController> {
  const GiftView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return controller.isRecapView.value
            ? _buildRecapView(context)
            : _buildEntryView(context);
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ENTRY VIEW
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEntryView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Hadiah Poin',
      scrollable: false,
      headingWidget: _buildHeadingSection(context),
      tableWidget: Expanded(child: _buildTableSection(context)),
      summaryWidget: _buildSummaryFooter(),
      buttonBar: _buildButtonBar(context),
    );
  }

  Widget _buildHeadingSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sales & date info row
          Row(
            children: [
              Expanded(
                child: Obx(() => Text(
                      'Sales: ${controller.salesName.value}',
                      style: NativeFonts.summaryText(),
                    )),
              ),
              Obx(() => Text(
                    'Tgl: ${controller.selectedDate.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ],
          ),
          const SizedBox(height: 4),
          // Customer spinner
          Row(
            children: [
              const Text('Customer: ', style: TextStyle(fontSize: 14)),
              Expanded(
                child: Obx(() {
                  final items = controller.customerList
                      .map((c) => DropdownMenuItem<String>(
                            value: c.idCust,
                            child: Text(c.nama),
                          ))
                      .toList();
                  return NativeSpinner<String>(
                    items: items,
                    value: controller.selectedCustomer.value?.idCust,
                    hint: 'Pilih Customer',
                    onChanged: (val) {
                      if (val != null) {
                        final cust = controller.customerList
                            .firstWhereOrNull((c) => c.idCust == val);
                        controller.onCustomerChanged(cust);
                      }
                    },
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Input row for gift item
          _buildGiftInputRow(context),
        ],
      ),
    );
  }

  Widget _buildGiftInputRow(BuildContext context) {
    final itemNameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: NativeTextField(
            controller: itemNameCtrl,
            hint: 'Nama Item Hadiah',
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: NativeTextField(
            controller: qtyCtrl,
            hint: 'Qty',
            keyboardType: TextInputType.number,
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          height: 36,
          child: ElevatedButton(
            onPressed: () {
              final itemName = itemNameCtrl.text.trim();
              final qty = int.tryParse(qtyCtrl.text) ?? 0;
              if (itemName.isEmpty) {
                Get.snackbar('Input Invalid', 'Nama item hadiah harus diisi.');
                return;
              }
              if (qty < 1) {
                Get.snackbar('Input Invalid', 'Qty harus minimal 1.');
                return;
              }
              controller.addGiftItem(itemName, qty);
              itemNameCtrl.clear();
              qtyCtrl.clear();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Tambah', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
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
              TableColumnDef(title: 'Item Hadiah', width: 180),
              TableColumnDef(title: 'Qty', width: 60),
              TableColumnDef(title: 'Hapus', width: 60),
            ],
          ),
        ),
        // Gift items list
        Expanded(
          child: Obx(() {
            if (controller.giftItems.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada item hadiah',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 335, // sum of column widths
                child: ListView.builder(
                  itemCount: controller.giftItems.length,
                  itemBuilder: (context, index) {
                    final item = controller.giftItems[index];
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
                            width: 180,
                            child: Text(
                              item['item'] as String,
                              style: NativeFonts.summaryText(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(
                            width: 60,
                            child: Text(
                              '${item['qty']}',
                              textAlign: TextAlign.center,
                              style: NativeFonts.summaryText(),
                            ),
                          ),
                          SizedBox(
                            width: 60,
                            child: GestureDetector(
                              onTap: () => controller.removeGiftItem(index),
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
                'Jml Item: ${controller.giftItems.length}',
                style: NativeFonts.summaryText(),
              ),
              const Spacer(),
              Text(
                'Total Qty: ${controller.giftItems.fold<int>(0, (sum, item) => sum + (item['qty'] as int))}',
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () => controller.saveGift(),
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => controller.toggleView(),
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Rekap'),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP VIEW
  // ═══════════════════════════════════════════════════════════════

  Widget _buildRecapView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Rekap Hadiah Poin',
      scrollable: false,
      headingWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Obx(() => Text(
                    'Sales: ${controller.salesName.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ),
            Obx(() => Text(
                  'Tgl: ${controller.selectedDate.value}',
                  style: NativeFonts.summaryText(),
                )),
          ],
        ),
      ),
      tableWidget: Expanded(child: _buildRecapTable(context)),
      buttonBar: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => controller.toggleView(),
              style: ElevatedButton.styleFrom(
                backgroundColor: NativeColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Entry Baru'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecapTable(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: NativeTableHeader(
            columns: const [
              TableColumnDef(title: 'No', width: 35),
              TableColumnDef(title: 'Customer', width: 150),
              TableColumnDef(title: 'Jml Item', width: 70),
              TableColumnDef(title: 'Sync', width: 60),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.giftRecap.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada data hadiah hari ini',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 315,
                child: _GiftRecapList(
                  items: controller.giftRecap,
                  onTap: (item) => _showGiftDetail(
                    context,
                    item['idcust'] as String,
                    item['customer'] as String,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DETAIL VIEW (Bottom sheet)
  // ═══════════════════════════════════════════════════════════════

  void _showGiftDetail(
      BuildContext context, String idcust, String customerName) async {
    final details = await controller.loadGiftDetail(idcust);

    if (!context.mounted) return;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Hadiah - $customerName',
              style: NativeFonts.subtitle(),
            ),
            const SizedBox(height: 12),
            // Table header
            NativeTableHeader(
              columns: const [
                TableColumnDef(title: 'No', width: 35),
                TableColumnDef(title: 'Item', width: 180),
                TableColumnDef(title: 'Qty', width: 60),
              ],
            ),
            Expanded(
              child: details.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada data',
                        style: NativeFonts.summaryText(),
                      ),
                    )
                  : ListView.builder(
                      itemCount: details.length,
                      itemBuilder: (context, idx) {
                        final gift = details[idx];
                        return Container(
                          color: idx.isEven
                              ? Colors.white
                              : const Color(0xFFF5F5F5),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 35,
                                child: Text(
                                  '${idx + 1}',
                                  textAlign: TextAlign.center,
                                  style: NativeFonts.summaryText(),
                                ),
                              ),
                              SizedBox(
                                width: 180,
                                child: Text(
                                  gift.item,
                                  style: NativeFonts.summaryText(),
                                ),
                              ),
                              SizedBox(
                                width: 60,
                                child: Text(
                                  '${gift.qty}',
                                  textAlign: TextAlign.center,
                                  style: NativeFonts.summaryText(),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            Center(
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NativeColors.backgroundGray,
                  foregroundColor: NativeColors.textDark,
                ),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }
}

/// Stateful list with single-choice selection (bg_key highlight) for Gift recap.
class _GiftRecapList extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final void Function(Map<String, dynamic> item) onTap;

  const _GiftRecapList({required this.items, required this.onTap});

  @override
  State<_GiftRecapList> createState() => _GiftRecapListState();
}

class _GiftRecapListState extends State<_GiftRecapList> {
  int? _selectedIndex;

  /// bg_key selection highlight color matching native selector.
  static const Color _selectionHighlight = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.items.length,
      itemBuilder: (context, index) {
        final item = widget.items[index];
        final isSelected = _selectedIndex == index;
        final syncStatus = item['status_sync'] as String;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedIndex = isSelected ? null : index;
            });
          },
          onDoubleTap: () => widget.onTap(item),
          child: Container(
            color: isSelected
                ? _selectionHighlight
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
                  width: 150,
                  child: Text(
                    item['customer'] as String,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    '${item['item_count']}',
                    textAlign: TextAlign.center,
                    style: NativeFonts.summaryText(),
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Icon(
                    syncStatus == '1' ? Icons.cloud_done : Icons.cloud_off,
                    size: 16,
                    color: syncStatus == '1' ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
