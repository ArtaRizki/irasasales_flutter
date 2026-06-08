import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../data/models/models.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_table_header.dart';
import 'competitor_controller.dart';

/// View for the Competitor module using NativeEntryScaffold.
///
/// Displays competitor data entry with customer selector, product input,
/// and recap table with native-styled headers and selection highlighting.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 16.2, 16.3
class CompetitorView extends GetView<CompetitorController> {
  const CompetitorView({super.key});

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
      subtitle: 'Kompetitor',
      scrollable: true,
      headingWidget: _buildHeadingSection(context),
      tableWidget: _buildInputSection(context),
      summaryWidget: const SizedBox.shrink(),
      buttonBar: _buildButtonBar(context),
    );
  }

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
                    'Tgl: ${controller.selectedDate.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ],
          ),
          const SizedBox(height: 4),
          Obx(() => Text(
                'Kendaraan: ${controller.noKendaraan.value}',
                style: NativeFonts.summaryText(),
              )),
          const SizedBox(height: 8),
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
        ],
      ),
    );
  }

  Widget _buildInputSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Data Produk Kompetitor', style: NativeFonts.label()),
          const SizedBox(height: 8),
          // Product name
          NativeTextField(
            hint: 'Nama Produk Kompetitor',
            maxLength: 100,
            onChanged: (val) => controller.productName.value = val,
          ),
          const SizedBox(height: 8),
          // Price
          Row(
            children: [
              Expanded(
                child: NativeTextField(
                  hint: 'Harga',
                  keyboardType: TextInputType.number,
                  onChanged: (val) =>
                      controller.price.value = int.tryParse(val) ?? 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NativeTextField(
                  hint: 'Qty',
                  keyboardType: TextInputType.number,
                  onChanged: (val) =>
                      controller.quantity.value = int.tryParse(val) ?? 0,
                ),
              ),
            ],
          ),
        ],
      ),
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
            onPressed: () => controller.saveCompetitor(),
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
      subtitle: 'Rekap Kompetitor',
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
              TableColumnDef(title: 'Customer', width: 120),
              TableColumnDef(title: 'Produk', width: 120),
              TableColumnDef(title: 'Harga', width: 80),
              TableColumnDef(title: 'Qty', width: 50),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.competitorRecap.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada data kompetitor hari ini',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 405, // sum of column widths
                child: _CompetitorRecapList(
                  items: controller.competitorRecap,
                  onTap: (item) => _showDetailDialog(context, item),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DETAIL DIALOG
  // ═══════════════════════════════════════════════════════════════

  void _showDetailDialog(BuildContext context, DataKompetitor item) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detail Kompetitor', style: NativeFonts.subtitle()),
            const Divider(),
            _buildDetailRow('Customer', item.customer),
            _buildDetailRow('Produk', item.produk),
            _buildDetailRow('Harga', 'Rp ${_formatNumber(item.harga)}'),
            _buildDetailRow('Qty', '${item.qty}'),
            _buildDetailRow('Tanggal', item.tanggal),
            _buildDetailRow('Sales', item.sales),
            const SizedBox(height: 16),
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
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: NativeFonts.summaryText()),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style:
                  NativeFonts.summaryText().copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
  }
}

/// Stateful list with single-choice selection (bg_key highlight) for Competitor recap.
class _CompetitorRecapList extends StatefulWidget {
  final List<DataKompetitor> items;
  final void Function(DataKompetitor item) onTap;

  const _CompetitorRecapList({required this.items, required this.onTap});

  @override
  State<_CompetitorRecapList> createState() => _CompetitorRecapListState();
}

class _CompetitorRecapListState extends State<_CompetitorRecapList> {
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
                  width: 120,
                  child: Text(
                    item.customer,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    item.produk,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    item.harga.toString().replaceAllMapped(
                          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                          (match) => '${match[1]}.',
                        ),
                    textAlign: TextAlign.right,
                    style: NativeFonts.summaryText(),
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Text(
                    '${item.qty}',
                    textAlign: TextAlign.center,
                    style: NativeFonts.summaryText(),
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
