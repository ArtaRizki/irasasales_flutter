import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../data/models/models.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_table_header.dart';
import 'sample_controller.dart';

/// Sample Entry screen rewritten to match native activity_sampel.xml layout.
///
/// Uses NativeEntryScaffold with title "PENJUALAN" and subtitle "SAMPEL".
/// Table columns: No(35), Produk(70), Qty(80), Harga(60), Jumlah(100),
/// Turun(90), Kategori(100), Poin(50).
/// Communication section includes sync/lock buttons (50dp x 50dp).
/// Summary footer shows "Jml Item", "Jml Poin", "Total Disk (%)" on left,
/// Subtotal/Diskon/Total on right at 13sp.
///
/// Requirements: 18.1, 18.2, 18.3, 7.1, 7.2, 7.5, 7.6
class SampleView extends GetView<SampleController> {
  const SampleView({super.key});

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
  // ENTRY VIEW — NativeEntryScaffold pattern
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEntryView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'SAMPEL',
      scrollable: false,
      headingWidget: _buildHeadingSection(),
      phoneSection: _buildPhoneSection(),
      tableWidget: _buildTableSection(),
      summaryWidget: _buildSummaryFooter(),
      buttonBar: _buildButtonBar(),
    );
  }

  // ── Heading Section ─────────────────────────────────────────────
  // Scan button + area autocomplete + customer spinner + nota/date labels
  // + sync/lock buttons (communication section)
  Widget _buildHeadingSection() {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 6),
      child: Column(
        children: [
          // Top row: scan button, area/customer, nota/date
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Scan button (55dp x 55dp, ic_scan)
              GestureDetector(
                onTap: () {
                  // Scan action placeholder
                },
                child: Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: NativeColors.headerGreen,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Area autocomplete + Customer spinner
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Area autocomplete (130dp x 28dp, green bg, white text)
                  NativeAutocomplete(
                    hint: 'Daerah',
                    onChanged: (val) {
                      // Area filter placeholder
                    },
                  ),
                  const SizedBox(height: 5),

                  // Customer spinner (130dp x 28dp)
                  SizedBox(
                    width: 130,
                    height: 28,
                    child: Obx(() {
                      final items = controller.customerList
                          .map((c) => DropdownMenuItem<CustomerModel>(
                                value: c,
                                child: Text(
                                  c.nama,
                                  style: NativeFonts.spinnerItem(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList();
                      return DropdownButton<CustomerModel>(
                        value: controller.selectedCustomer.value,
                        items: items,
                        onChanged: (val) => controller.onCustomerChanged(val),
                        isExpanded: true,
                        underline: Container(
                          height: 1,
                          color: NativeColors.primary,
                        ),
                        isDense: true,
                        style: NativeFonts.spinnerItem()
                            .copyWith(color: NativeColors.textDark),
                        hint: Text('Customer', style: NativeFonts.spinnerItem()),
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(width: 3),

              // Nota & Date info (fills remaining space)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nota row
                    SizedBox(
                      height: 20,
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 50,
                            child: Text('Nomor :', style: TextStyle(fontSize: 14)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Obx(() => Text(
                                  controller.salesInitial.value,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )),
                          ),
                        ],
                      ),
                    ),
                    // Date row
                    Row(
                      children: [
                        const SizedBox(
                          width: 60,
                          child: Text('Tanggal :', style: TextStyle(fontSize: 14)),
                        ),
                        Expanded(
                          child: Obx(() => Text(
                                controller.selectedDate.value,
                                style: const TextStyle(fontSize: 14),
                              )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Phone Section with sync/lock buttons ────────────────────────
  Widget _buildPhoneSection() {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Phone numbers column
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Phone row 1
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Text('No Telp 1 :', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 3),
                    Obx(() {
                      final cust = controller.selectedCustomer.value;
                      return SizedBox(
                        width: 130,
                        child: Text(
                          cust?.telp1 ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }),
                    const SizedBox(width: 5),
                    // Phone action icons (24dp each)
                    Image.asset('assets/images/phone_call.png',
                        width: 24, height: 24,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.call, size: 24)),
                    const SizedBox(width: 5),
                    Image.asset('assets/images/phone_chat.png',
                        width: 24, height: 24,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.chat, size: 24)),
                    const SizedBox(width: 5),
                    Image.asset('assets/images/phone_contact.png',
                        width: 24, height: 24,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.contacts, size: 24)),
                  ],
                ),
              ),
              // Phone row 2
              Row(
                children: [
                  const Text('No Telp 2 :', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 3),
                  Obx(() {
                    final cust = controller.selectedCustomer.value;
                    return SizedBox(
                      width: 130,
                      child: Text(
                        cust?.telp2 ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }),
                  const SizedBox(width: 5),
                  Image.asset('assets/images/phone_call.png',
                      width: 24, height: 24,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.call, size: 24)),
                  const SizedBox(width: 5),
                  Image.asset('assets/images/phone_chat.png',
                      width: 24, height: 24,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.chat, size: 24)),
                  const SizedBox(width: 5),
                  Image.asset('assets/images/phone_contact.png',
                      width: 24, height: 24,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.contacts, size: 24)),
                ],
              ),
            ],
          ),
          const SizedBox(width: 5),

          // Sync/Refresh button (50dp x 50dp, sync drawable)
          GestureDetector(
            onTap: () => controller.loadRecap(),
            child: Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.only(top: 5),
              child: Image.asset(
                'assets/images/sync2.png',
                width: 50,
                height: 50,
                errorBuilder: (_, __, ___) => Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    border: Border.all(color: NativeColors.headerGreen),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.sync,
                      color: NativeColors.headerGreen, size: 30),
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),

          // Lock button (50dp x 50dp, ic_lock tinted #228B22, initially hidden)
          Obx(() {
            // Lock button is initially hidden; shown based on controller state
            // For now we keep it hidden (visibility: gone in native)
            if (controller.selectedCustomer.value == null) {
              return const SizedBox.shrink();
            }
            return GestureDetector(
              onTap: () {
                // Lock action placeholder
              },
              child: Container(
                width: 50,
                height: 50,
                margin: const EdgeInsets.only(top: 5),
                child: Image.asset(
                  'assets/images/ic_lock.png',
                  width: 50,
                  height: 50,
                  color: NativeColors.headerGreen,
                  errorBuilder: (_, __, ___) => Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(color: NativeColors.headerGreen),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.lock,
                        color: NativeColors.headerGreen, size: 30),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Table Section (Header + Scrollable list) ────────────────────
  Widget _buildTableSection() {
    return Expanded(
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            children: [
              // Table header: green cells with white text
              const NativeTableHeader(
                columns: [
                  TableColumnDef(title: 'No', width: 35),
                  TableColumnDef(title: 'Produk', width: 70),
                  TableColumnDef(title: 'Qty', width: 80),
                  TableColumnDef(title: 'Harga', width: 60),
                  TableColumnDef(title: 'Jumlah', width: 100),
                  TableColumnDef(title: 'Turun', width: 90),
                  TableColumnDef(title: 'Kategori', width: 100),
                  TableColumnDef(title: 'Poin', width: 50),
                ],
              ),
              // Table rows from sampleItems
              Obx(() {
                if (controller.sampleItems.isEmpty) {
                  return const SizedBox(height: 40);
                }
                return Column(
                  children: controller.sampleItems.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    return _buildTableRow(idx + 1, item);
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableRow(int no, SampleItemModel item) {
    return Row(
      children: [
        _tableCell(35, '$no'),
        _tableCell(70, item.produkNama),
        _tableCell(80, '${item.pcs}'),
        _tableCell(60, '0'),
        _tableCell(100, '0'),
        _tableCell(90, '${item.dus}'),
        _tableCell(100, ''),
        _tableCell(50, '0'),
      ],
    );
  }

  Widget _tableCell(double width, String text) {
    return Container(
      width: width,
      height: 28,
      margin: const EdgeInsets.only(right: 1),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13),
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  // ── Summary Footer ──────────────────────────────────────────────
  // Left side: Jml Item, Jml Poin, Total Disk (%) at 13sp
  // Right side: Subtotal, Diskon, Total at 13sp
  Widget _buildSummaryFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column: Jml Item, Jml Poin, Total Disk (%)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Jml Item : ', style: NativeFonts.summaryText()),
                    Obx(() => Text(
                          '${controller.sampleItems.length}',
                          style: NativeFonts.summaryText()
                              .copyWith(fontWeight: FontWeight.bold),
                        )),
                  ],
                ),
                Row(
                  children: [
                    Text('Jml Poin : ', style: NativeFonts.summaryText()),
                    Text(
                      '0',
                      style: NativeFonts.summaryText()
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text('Total Disk (%) : ', style: NativeFonts.summaryText()),
                    Text(
                      '0',
                      style: NativeFonts.summaryText()
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Right column: Subtotal, Diskon, Total
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(' Subtotal : ', style: NativeFonts.summaryText()),
                    SizedBox(
                      width: 60,
                      child: Text(
                        '0',
                        style: NativeFonts.summaryText()
                            .copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(' Diskon : ', style: NativeFonts.summaryText()),
                    SizedBox(
                      width: 60,
                      child: Text(
                        '0',
                        style: NativeFonts.summaryText()
                            .copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(' Total : ', style: NativeFonts.summaryText()),
                    SizedBox(
                      width: 60,
                      child: Text(
                        '0',
                        style: NativeFonts.summaryText()
                            .copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Button Bar ──────────────────────────────────────────────────
  Widget _buildButtonBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Cetak Ambil Barang button
          SizedBox(
            width: 120,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                // Print SOS action
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(4),
              ),
              child: const Text(
                'Cetak Ambil\nBarang',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Batal Sampel button
          SizedBox(
            width: 85,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                // Cancel action
                controller.selectedCustomer.value = null;
                controller.sampleItems.clear();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(4),
              ),
              child: const Text(
                'Batal\nSampel',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Pembayaran button
          SizedBox(
            width: 120,
            height: 60,
            child: ElevatedButton(
              onPressed: () => controller.saveSample(),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(4),
              ),
              child: const Text(
                'Pembayaran',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP VIEW (preserved from original)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildRecapView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'SAMPEL - REKAP',
      headingWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(() => Text(
                  'Sales: ${controller.salesName.value}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                )),
            TextButton.icon(
              onPressed: () => controller.toggleView(),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Entry Baru'),
            ),
          ],
        ),
      ),
      tableWidget: Expanded(
        child: Obx(() {
          if (controller.sampleRecap.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada data sampel hari ini',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: controller.sampleRecap.length,
            itemBuilder: (context, idx) {
              final item = controller.sampleRecap[idx];
              final isSynced = item.statusSync == '1';

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: NativeColors.headerGreen.withValues(alpha: 0.1),
                    child: const Icon(Icons.science,
                        color: NativeColors.headerGreen),
                  ),
                  title: Text(
                    item.customer,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Nota: ${item.nonota} • ${item.totalTransaksi} produk',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: Icon(
                    isSynced ? Icons.cloud_done : Icons.cloud_off,
                    color: isSynced ? Colors.green : Colors.red,
                    size: 20,
                  ),
                ),
              );
            },
          );
        }),
      ),
      buttonBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ElevatedButton(
          onPressed: () => controller.toggleView(),
          child: const Text('Kembali ke Entry'),
        ),
      ),
    );
  }
}
