import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_table_header.dart';
import 'sales_order_entry_controller.dart';
import '../../data/models/models.dart';

class SalesOrderEntryView extends GetView<SalesOrderEntryController> {
  const SalesOrderEntryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NativeEntryScaffold(
        title: 'PENJUALAN',
        subtitle: controller.salesName.value,
        scrollable: true,
        headingWidget: _buildHeadingSection(),
        tableWidget: _buildTableSection(),
        summaryWidget: _buildSummarySection(),
        buttonBar: _buildButtonBar(),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HEADING SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildHeadingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Scan button + Area autocomplete + Customer spinner
          Row(
            children: [
              // Scan button 55dp x 55dp with ic_scan tinted #228B22
              SizedBox(
                width: 55,
                height: 55,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    // Scan barcode action
                  },
                  icon: Image.asset(
                    'assets/images/ic_scan.png',
                    width: 55,
                    height: 55,
                    color: NativeColors.headerGreen,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.qr_code_scanner,
                      size: 40,
                      color: NativeColors.headerGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Area autocomplete (NativeAutocomplete 130dp x 28dp)
              Obx(() => NativeAutocomplete(
                    hint: 'Daerah',
                    controller: TextEditingController(
                      text: controller.selectedDaerah.value,
                    ),
                    onChanged: (val) {
                      // Filter daerah list
                      final match = controller.daerahList
                          .firstWhereOrNull((d) => d.daerah.toLowerCase() == val.toLowerCase());
                      if (match != null) {
                        controller.onDaerahChanged(match.daerah);
                      }
                    },
                  )),
              const SizedBox(width: 8),
              // Customer spinner (NativeSpinner 125dp)
              Expanded(
                child: Obx(() => NativeSpinner<String>(
                      width: 125,
                      hint: 'Customer',
                      value: controller.selectedCustomer.value?.idCust,
                      items: controller.customerList
                          .map((c) => DropdownMenuItem<String>(
                                value: c.idCust,
                                child: Text(c.nama),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final cust = controller.customerList
                              .firstWhereOrNull((c) => c.idCust == val);
                          controller.onCustomerChanged(cust);
                        }
                      },
                    )),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Row 2: Nota and Date labels
          Row(
            children: [
              Obx(() => Text(
                    'Nota: ${controller.nonota.value}',
                    style: NativeFonts.summaryText(),
                  )),
              const SizedBox(width: 16),
              Obx(() => Text(
                    'Tgl: ${controller.selectedDate.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ],
          ),
          const SizedBox(height: 4),
          // Row 3: Poin Hadiah info row (Req 8.2)
          Obx(() => Row(
                children: [
                  Text(
                    'Poin Hadiah: ${controller.totalPoin.value}',
                    style: NativeFonts.summaryText().copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Diskon: ${controller.discountPercentage.value}%',
                    style: NativeFonts.summaryText(),
                  ),
                ],
              )),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TABLE SECTION (Horizontally scrollable)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildTableSection() {
    const columns = [
      TableColumnDef(title: 'No', width: 35),
      TableColumnDef(title: 'Produk', width: 70),
      TableColumnDef(title: 'Qty', width: 80),
      TableColumnDef(title: 'Harga', width: 60),
      TableColumnDef(title: 'Jumlah', width: 100),
      TableColumnDef(title: 'Poin', width: 50),
      TableColumnDef(title: 'Qty BS', width: 80),
      TableColumnDef(title: 'Sebab BS', width: 100),
      TableColumnDef(title: 'Kodeprod BS', width: 100),
      TableColumnDef(title: 'Expdate BS', width: 100),
      TableColumnDef(title: 'Keterangan Sebab BS', width: 300),
    ];

    // Calculate total width for the horizontal scroll content
    final totalWidth = columns.fold<double>(
        0, (sum, col) => sum + col.width + 1) - 1;

    return SizedBox(
      height: 170, // header (~30) + list (140)
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: totalWidth,
          child: Column(
            children: [
              // Table header
              NativeTableHeader(columns: columns),
              // Data list with 140dp height and bg_key selection highlight
              SizedBox(
                height: 140,
                child: Obx(() {
                  if (controller.cartItems.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada data',
                        style: TextStyle(fontSize: 13, color: NativeColors.hintGray),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: controller.cartItems.length,
                    itemBuilder: (context, idx) {
                      final item = controller.cartItems[idx];
                      return _buildTableRow(item, idx, totalWidth);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> item, int index, double totalWidth) {
    // Selection highlight using bg_key pattern (light green/yellow background)
    return GestureDetector(
      onTap: () {
        // Select item for editing/deletion
      },
      child: Container(
        width: totalWidth,
        decoration: BoxDecoration(
          // bg_key selection highlight - light green/yellow when selected
          color: index % 2 == 0
              ? Colors.white
              : const Color(0xFFF5F5F5),
          border: const Border(
            bottom: BorderSide(color: Color(0xFFE0E0E0), width: 0.5),
          ),
        ),
        child: Row(
          children: [
            _tableCell(35, '${index + 1}'),
            _tableCell(70, item['produk']?.toString() ?? ''),
            _tableCell(80, '${item['qty'] ?? 0}/${item['pcs'] ?? 0}'),
            _tableCell(60, '${item['harga'] ?? 0}'),
            _tableCell(100, '${item['jumlah'] ?? 0}'),
            _tableCell(50, '${item['pointotal'] ?? 0}'),
            _tableCell(80, '${item['bsqty'] ?? 0}/${item['bspcs'] ?? 0}'),
            _tableCell(100, item['bssebab']?.toString() ?? ''),
            _tableCell(100, item['bskodeprod']?.toString() ?? ''),
            _tableCell(100, item['bsexpdate']?.toString() ?? ''),
            _tableCell(300, item['bssebabket']?.toString() ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _tableCell(double width, String text) {
    return Container(
      width: width,
      height: 28,
      margin: const EdgeInsets.only(right: 1),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontFamily: 'Roboto'),
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SUMMARY SECTION (bg_border2 bordered container)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSummarySection() {
    final rpFormat = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: NativeColors.primary, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Obx(() => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column: Jml Item, Jml Poin
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jml Item: ${controller.cartItems.length}',
                          style: NativeFonts.summaryText(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Jml Poin: ${controller.totalPoin.value}',
                          style: NativeFonts.summaryText(),
                        ),
                      ],
                    ),
                  ),
                  // Right column: Subtotal, Diskon, Total
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Subtotal: ${rpFormat.format(controller.totalBruto.value)}',
                          style: NativeFonts.summaryText(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Diskon: ${rpFormat.format(controller.discountAmount.value)}',
                          style: NativeFonts.summaryText(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Total: ${rpFormat.format(controller.totalNetto.value)}',
                          style: NativeFonts.summaryText().copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Diskon Akumulasi button (Req 4.6, 8.5, 8.6)
              // Visible only when both isDiskonAkumulasiActive AND isFiturAkumulasiAktif are true
              if (controller.showDiskonAkumulasi)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: ElevatedButton.icon(
                      onPressed: controller.isOfflineMode.value
                          ? null
                          : () => _handleDiskonAkumulasi(),
                      icon: const Icon(Icons.discount_rounded, size: 16),
                      label: const Text('Diskon Akumulasi', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NativeColors.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                ),
            ],
          )),
    );
  }

  void _handleDiskonAkumulasi() {
    // Invoke DiskonAkumulasiService via controller
    Get.snackbar('Diskon Akumulasi', 'Memuat detail diskon akumulasi...');
  }

  // ═══════════════════════════════════════════════════════════════
  // BUTTON BAR
  // ═══════════════════════════════════════════════════════════════

  Widget _buildButtonBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _actionButton('Tambah', () => _showProductInputDialog()),
            const SizedBox(width: 4),
            _actionButton('Simpan', () => controller.showCheckout()),
            const SizedBox(width: 4),
            _actionButton('Hapus', () => _handleDelete()),
            const SizedBox(width: 4),
            _actionButton('Cetak', () => _handlePrint()),
            const SizedBox(width: 4),
            _actionButton('Kirim', () => _handleSend()),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback onPressed) {
    return SizedBox(
      height: 36,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(label, style: const TextStyle(fontSize: 13)),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ACTION HANDLERS (preserved from existing logic)
  // ═══════════════════════════════════════════════════════════════

  void _showProductInputDialog() {
    _showProductSearchSheet(Get.context!);
  }

  void _handleDelete() {
    // Delete selected item from cart - prompt user
    if (controller.cartItems.isEmpty) {
      Get.snackbar('Info', 'Tidak ada item untuk dihapus');
      return;
    }
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Item'),
        content: const Text('Hapus item yang dipilih?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              if (controller.cartItems.isNotEmpty) {
                final lastItem = controller.cartItems.last;
                controller.deleteCartItem(lastItem['produk']?.toString() ?? '');
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _handlePrint() {
    Get.snackbar('Cetak', 'Fitur cetak');
  }

  void _handleSend() {
    Get.snackbar('Kirim', 'Fitur kirim');
  }

  // ═══════════════════════════════════════════════════════════════
  // SEARCH DIALOG SHEETS (preserved from existing logic)
  // ═══════════════════════════════════════════════════════════════

  void _showProductSearchSheet(BuildContext context) {
    final searchCtrl = TextEditingController();
    var filteredList = <ProdukModel>[].obs;
    filteredList.assignAll(controller.produkList);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            const Text('Cari Produk',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Ketik nama produk...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) {
                filteredList.assignAll(controller.produkList
                    .where((p) =>
                        p.nama.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final p = filteredList[idx];
                      return ListTile(
                        title: Text(p.nama,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            'ID: ${p.idProd} • Isi: ${p.isipeti}'),
                        onTap: () {
                          controller.onProductChanged(p);
                          Get.back();
                          _showQtyInputDialog(p);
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

  void _showQtyInputDialog(ProdukModel product) {
    final qtyCtrl = TextEditingController();
    final pcsCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('Input Qty - ${product.nama}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Qty (Peti/Dus)'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: pcsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Pcs (Eceran)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              controller.qtyInput.value =
                  int.tryParse(qtyCtrl.text) ?? 0;
              controller.pcsInput.value =
                  int.tryParse(pcsCtrl.text) ?? 0;
              controller.updateLivePricing();
              controller.addToCart();
              Get.back();
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}
