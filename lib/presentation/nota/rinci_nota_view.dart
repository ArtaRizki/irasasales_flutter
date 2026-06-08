import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'rinci_nota_controller.dart';

class RinciNotaView extends GetView<RinciNotaController> {
  const RinciNotaView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Load arguments passed from RekapNotaView
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final String nonota = args['nonota']?.toString() ?? '';
    final String customer = args['customer']?.toString() ?? '';
    final String tanggal = args['tanggal']?.toString() ?? '';
    final String daerah = args['daerah']?.toString() ?? '';
    final String waktu = args['waktu']?.toString() ?? '';
    final bool isCancelled = args['isCancelled'] == true;
    final bool isConfirmed = args['isConfirmed'] == true;
    final int totalTransaksi = (args['totalTransaksi'] as num? ?? 0).toInt();
    final String diskonStr = args['diskon']?.toString() ?? '0';
    final int diskon = (double.tryParse(diskonStr) ?? 0).toInt();
    final int bayartunai = (args['bayartunai'] as num? ?? 0).toInt();
    final int bayarbank = (args['bayarbank'] as num? ?? 0).toInt();
    final int bayartransfer = (args['bayartransfer'] as num? ?? 0).toInt();
    final int totalpoin = (args['poin'] as num? ?? 0).toInt();

    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rincian Nota'),
        centerTitle: true,
        actions: [
          if (!isCancelled)
            IconButton(
              icon: const Icon(Icons.print_rounded),
              tooltip: 'Cetak Receipt',
              onPressed: () => _showReceiptPreview(context, nonota, customer, tanggal, daerah, waktu, totalTransaksi, diskon, bayartunai, bayarbank, bayartransfer, totalpoin),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Invoice Header Card ─────────────────────────────────
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outlineVariant.withAlpha(50)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      nonota,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                    Row(
                      children: [
                        if (!isCancelled) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isConfirmed ? Colors.green.withAlpha(20) : Colors.grey.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isConfirmed ? Colors.green.withAlpha(80) : Colors.grey.withAlpha(80),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isConfirmed ? Icons.check_circle_rounded : Icons.pending_rounded,
                                  color: isConfirmed ? Colors.green : Colors.grey,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isConfirmed ? 'Confirmed' : 'Pending',
                                  style: TextStyle(
                                    color: isConfirmed ? Colors.green : Colors.grey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isCancelled ? cs.error.withAlpha(20) : Colors.green.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: isCancelled ? cs.error.withAlpha(80) : Colors.green.withAlpha(80)),
                          ),
                          child: Text(
                            isCancelled ? 'BATAL' : 'AKTIF',
                            style: TextStyle(
                              color: isCancelled ? cs.error : Colors.green,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  customer,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Daerah: $daerah • Waktu: ${waktu.length > 16 ? waktu.substring(11, 16) : waktu}',
                  style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const Divider(height: 24, thickness: 0.5),
                // Payment breakdown breakdown
                _InvoiceDetailRow(label: 'Total Transaksi', value: currencyFormat.format(totalTransaksi), isBold: true),
                if (diskon > 0)
                  _InvoiceDetailRow(label: 'Diskon', value: '- ${currencyFormat.format(diskon)}', color: cs.error),
                if (bayartunai > 0)
                  _InvoiceDetailRow(label: 'Bayar Tunai', value: currencyFormat.format(bayartunai)),
                if (bayarbank > 0)
                  _InvoiceDetailRow(label: 'Bayar EDC', value: currencyFormat.format(bayarbank)),
                if (bayartransfer > 0)
                  _InvoiceDetailRow(label: 'Bayar Transfer', value: currencyFormat.format(bayartransfer)),
                if (totalpoin > 0)
                  _InvoiceDetailRow(
                    label: 'Poin Diperoleh',
                    value: '$totalpoin Poin',
                    color: cs.tertiary,
                    isBold: true,
                  ),
              ],
            ),
          ),

          // ── Itemized List Header ────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Daftar Produk',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),

          // ── Itemized Detail List ────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.itemsList.isEmpty) {
                return Center(
                  child: Text(
                    'Tidak ada detail produk',
                    style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: controller.itemsList.length,
                itemBuilder: (context, index) {
                  final item = controller.itemsList[index];
                  final name = item['nama_produk']?.toString() ?? item['produk']?.toString() ?? '';
                  final isCancel = item['status'] == 'cancel';

                  final qtyPeti = (item['qty'] as num? ?? 0).toInt();
                  final qtyPcs = (item['pcs'] as num? ?? 0).toInt();
                  final harga = (item['harga'] as num? ?? 0).toInt();
                  final jumlah = (item['jumlah'] as num? ?? 0).toInt();

                  String qtyDisplay = '';
                  if (qtyPeti > 0) {
                    qtyDisplay += '$qtyPeti Peti';
                  }
                  if (qtyPcs > 0) {
                    if (qtyDisplay.isNotEmpty) qtyDisplay += ', ';
                    qtyDisplay += '$qtyPcs Pcs';
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: cs.outlineVariant.withAlpha(50)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                decoration: isCancel ? TextDecoration.lineThrough : null,
                                color: isCancel ? cs.error : cs.onSurface,
                              ),
                            ),
                          ),
                          if (isCancel)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: cs.error.withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Batal',
                                style: TextStyle(color: cs.error, fontSize: 9, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '$qtyDisplay @ ${currencyFormat.format(harga)}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                            decoration: isCancel ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      trailing: Text(
                        currencyFormat.format(jumlah),
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isCancel ? cs.error.withAlpha(100) : cs.primary,
                          decoration: isCancel ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showReceiptPreview(
    BuildContext context,
    String nonota,
    String customer,
    String tanggal,
    String daerah,
    String waktu,
    int totalTransaksi,
    int diskon,
    int bayartunai,
    int bayarbank,
    int bayartransfer,
    int totalpoin,
  ) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withAlpha(100),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Preview Struk Thermal',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.black),
            ),
            const SizedBox(height: 16),
            // Monospaced receipt simulation container
            Expanded(
              child: Container(
                width: 320,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4, offset: const Offset(0, 2))
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header
                      const Text(
                        'CV IKA RAYA SENTOSA',
                        style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, color: Colors.black, fontSize: 13),
                      ),
                      const Text(
                        'Jl. Raya Sentosa No. 12, Kudus',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      const Text(
                        'Telp: (0291) 438274',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      const Text(
                        '================================',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      // Meta details
                      _ReceiptTextRow(left: 'Nota :', right: nonota),
                      _ReceiptTextRow(left: 'Cust :', right: customer),
                      _ReceiptTextRow(left: 'Tgl  :', right: '$tanggal $waktu'),
                      _ReceiptTextRow(left: 'Sales:', right: controller.sales),
                      const Text(
                        '--------------------------------',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      // List items
                      Obx(() => Column(
                            children: controller.itemsList.map((item) {
                              final name = item['nama_produk']?.toString() ?? item['produk']?.toString() ?? '';
                              final isCancel = item['status'] == 'cancel';
                              if (isCancel) return const SizedBox.shrink();

                              final qtyPeti = (item['qty'] as num? ?? 0).toInt();
                              final qtyPcs = (item['pcs'] as num? ?? 0).toInt();
                              final harga = (item['harga'] as num? ?? 0).toInt();
                              final jumlah = (item['jumlah'] as num? ?? 0).toInt();

                              String qtyStr = '';
                              if (qtyPeti > 0) qtyStr += '${qtyPeti}pt';
                              if (qtyPcs > 0) qtyStr += '${qtyPcs}pc';

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name.toUpperCase(),
                                    style: const TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                                  ),
                                  _ReceiptTextRow(
                                    left: '  $qtyStr x ${currencyFormat.format(harga)}',
                                    right: currencyFormat.format(jumlah),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                              );
                            }).toList(),
                          )),
                      const Text(
                        '--------------------------------',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      // Summary calculations
                      _ReceiptTextRow(left: 'Subtotal:', right: currencyFormat.format(totalTransaksi)),
                      if (diskon > 0)
                        _ReceiptTextRow(left: 'Diskon  :', right: '-${currencyFormat.format(diskon)}'),
                      _ReceiptTextRow(left: 'Netto   :', right: currencyFormat.format(totalTransaksi - diskon)),
                      const Text(
                        '--------------------------------',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      if (bayartunai > 0)
                        _ReceiptTextRow(left: 'Tunai   :', right: currencyFormat.format(bayartunai)),
                      if (bayarbank > 0)
                        _ReceiptTextRow(left: 'EDC     :', right: currencyFormat.format(bayarbank)),
                      if (bayartransfer > 0)
                        _ReceiptTextRow(left: 'Transfer:', right: currencyFormat.format(bayartransfer)),
                      if (totalpoin > 0)
                        _ReceiptTextRow(left: 'Poin    :', right: '+$totalpoin'),
                      const Text(
                        '================================',
                        style: TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
                      ),
                      const Text(
                        'TERIMA KASIH ATAS KUNJUNGAN ANDA',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, color: Colors.black, fontSize: 11),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.print_rounded),
                label: const Text('Print Struk Sekarang'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: cs.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Get.back();
                  Get.snackbar(
                    'Bluetooth Printer',
                    'Mengirim data struk thermal ke printer bluetooth...',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _InvoiceDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _InvoiceDetailRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? Theme.of(context).colorScheme.onSurface;
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: themeColor,
          fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textStyle),
          Text(value, style: textStyle),
        ],
      ),
    );
  }
}

class _ReceiptTextRow extends StatelessWidget {
  final String left;
  final String right;

  const _ReceiptTextRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            left,
            style: const TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
          ),
          Text(
            right,
            style: const TextStyle(fontFamily: 'Courier', color: Colors.black, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
