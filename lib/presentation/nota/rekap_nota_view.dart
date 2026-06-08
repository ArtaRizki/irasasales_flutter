import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../app/routes.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_table_header.dart';
import 'rekap_nota_controller.dart';

/// Rekap Nota screen matching native layout.
///
/// NativeToolbar + subtitle + date filter + NativeTableHeader + scrollable list
/// with single-choice selection highlight (bg_key = Color(0xFFE8F5E9)).
///
/// Requirements: 12.1, 12.2, 12.3, 12.4, 16.1, 16.2, 16.4
class RekapNotaView extends GetView<RekapNotaController> {
  const RekapNotaView({super.key});

  /// bg_key selection highlight color matching native selector.
  static const Color _selectionHighlight = Color(0xFFE8F5E9);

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
      subtitle: 'Rekap Nota',
      scrollable: false,
      headingWidget: _buildFilterSection(context),
      tableWidget: Expanded(child: _buildTableSection(context)),
      summaryWidget: _buildSummaryFooter(),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // FILTER / SEARCH SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildFilterSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => Text(
                  'Tanggal: ${controller.formattedDisplayDate}',
                  style: NativeFonts.summaryText(),
                )),
          ),
          SizedBox(
            height: 28,
            child: ElevatedButton(
              onPressed: () => _selectDate(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: NativeColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child:
                  const Text('Pilih Tanggal', style: TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(width: 8),
          Obx(() => Text(
                'Kend: ${controller.noKendaraan.value.isEmpty ? "-" : controller.noKendaraan.value}',
                style: NativeFonts.summaryText(),
              )),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // TABLE SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildTableSection(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: NativeTableHeader(
            columns: const [
              TableColumnDef(title: 'No', width: 35),
              TableColumnDef(title: 'No Nota', width: 100),
              TableColumnDef(title: 'Customer', width: 120),
              TableColumnDef(title: 'Daerah', width: 80),
              TableColumnDef(title: 'Total', width: 100),
              TableColumnDef(title: 'Poin', width: 50),
              TableColumnDef(title: 'Status', width: 70),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.invoicesList.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada Nota Penjualan',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 555, // sum of column widths
                child: _InvoiceListView(
                  invoices: controller.invoicesList,
                  confirmedInvoices: controller.confirmedInvoices,
                  onCancel: (nonota) => _showCancelDialog(context, nonota),
                  onTapItem: (invoice) {
                    final nonota = invoice['nonota']?.toString() ?? '';
                    final customer = invoice['customer']?.toString() ?? '';
                    Get.toNamed(
                      AppRoutes.rinciNota,
                      arguments: {
                        'nonota': nonota,
                        'customer': customer,
                        'tanggal': invoice['tgl']?.toString() ?? '',
                        'id_cust': invoice['id_cust']?.toString() ?? '',
                        'daerah': invoice['daerah']?.toString() ?? '',
                        'waktu': invoice['waktu_awal']?.toString() ?? '',
                        'isCancelled': (invoice['keterangan']?.toString() ?? '')
                            .contains('<!--Batal-->'),
                        'totalTransaksi': invoice['totalTransaksi'] ?? 0,
                        'diskon': invoice['diskon'] ?? '0',
                        'bayartunai': invoice['bayartunai'] ?? 0,
                        'bayarbank': invoice['bayarbank'] ?? 0,
                        'bayartransfer': invoice['bayartransfer'] ?? 0,
                        'poin': invoice['totalpoin'] ?? 0,
                        'isConfirmed':
                            controller.confirmedInvoices[nonota] ?? false,
                      },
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
      child: Obx(() {
        final currFmt =
            NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
        return Column(
          children: [
            Row(
              children: [
                Text(
                  'Jml Nota: ${controller.totalNota.value}',
                  style: NativeFonts.summaryText(),
                ),
                const SizedBox(width: 16),
                Text(
                  'Jml Poin: ${controller.totalPoin.value}',
                  style: NativeFonts.summaryText(),
                ),
                const Spacer(),
                Text(
                  'Total: ${currFmt.format(controller.totalNetto.value)}',
                  style: NativeFonts.summaryText()
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  'Tunai: ${currFmt.format(controller.totalTunai.value)}',
                  style: NativeFonts.summaryText(),
                ),
                const SizedBox(width: 8),
                Text(
                  'EDC: ${currFmt.format(controller.totalEDC.value)}',
                  style: NativeFonts.summaryText(),
                ),
                const SizedBox(width: 8),
                Text(
                  'TF: ${currFmt.format(controller.totalTransfer.value)}',
                  style: NativeFonts.summaryText(),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DIALOGS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      controller.updateDate(picked);
    }
  }

  void _showCancelDialog(BuildContext context, String nonota) {
    final passwordController = TextEditingController();
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: const Text('Batalkan Nota'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Konfirmasi pembatalan untuk nota $nonota.'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password Otorisasi',
                    hintText: 'Masukkan password',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      (val == null || val.isEmpty) ? 'Password wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: reasonController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alasan Pembatalan',
                    hintText: 'Tuliskan alasan...',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Alasan wajib diisi'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() == true) {
                Get.back();
                try {
                  await controller.cancelInvoice(
                    nonota,
                    reasonController.text,
                    passwordController.text,
                  );
                  Get.snackbar('Sukses', 'Nota $nonota berhasil dibatalkan.',
                      snackPosition: SnackPosition.BOTTOM);
                } catch (e) {
                  Get.snackbar('Gagal', e.toString(),
                      snackPosition: SnackPosition.BOTTOM);
                }
              }
            },
            child: const Text('Batalkan Nota'),
          ),
        ],
      ),
    );
  }
}

/// Stateful list with single-choice selection (bg_key highlight).
class _InvoiceListView extends StatefulWidget {
  final List<Map<String, dynamic>> invoices;
  final Map<String, bool> confirmedInvoices;
  final void Function(String nonota) onCancel;
  final void Function(Map<String, dynamic> invoice) onTapItem;

  const _InvoiceListView({
    required this.invoices,
    required this.confirmedInvoices,
    required this.onCancel,
    required this.onTapItem,
  });

  @override
  State<_InvoiceListView> createState() => _InvoiceListViewState();
}

class _InvoiceListViewState extends State<_InvoiceListView> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.invoices.length,
      itemBuilder: (context, index) {
        final invoice = widget.invoices[index];
        final isSelected = _selectedIndex == index;

        final nonota = invoice['nonota']?.toString() ?? '';
        final keterangan = invoice['keterangan']?.toString() ?? '';
        final isCancelled = keterangan.contains('<!--Batal-->');
        final isSynced = invoice['statusSync'] == '1';
        final isTidakAmbil = nonota == 'TIDAKAMBIL';

        String statusText = 'Pending';
        if (isCancelled) {
          statusText = 'Batal';
        } else if (isSynced) {
          statusText = 'Synced';
        } else if (isTidakAmbil) {
          statusText = 'Tdk Ambil';
        }

        final currencyFormat = NumberFormat('#,###', 'id_ID');
        final total = (invoice['totalTransaksi'] as num? ?? 0).toInt();

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedIndex = isSelected ? null : index;
            });
          },
          onDoubleTap: () => widget.onTapItem(invoice),
          onLongPress: () {
            if (!isCancelled && !isSynced && !isTidakAmbil) {
              widget.onCancel(nonota);
            }
          },
          child: Container(
            color: isSelected
                ? RekapNotaView._selectionHighlight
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
                  width: 100,
                  child: Text(
                    nonota,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    invoice['customer']?.toString() ?? '',
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    invoice['daerah']?.toString() ?? '',
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    isTidakAmbil ? '-' : currencyFormat.format(total),
                    style: NativeFonts.summaryText(),
                    textAlign: TextAlign.right,
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Text(
                    '${invoice['totalpoin'] ?? 0}',
                    textAlign: TextAlign.center,
                    style: NativeFonts.summaryText(),
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    statusText,
                    textAlign: TextAlign.center,
                    style: NativeFonts.summaryText().copyWith(
                          fontSize: 11,
                          color: isCancelled
                              ? Colors.red
                              : (isSynced ? Colors.green : Colors.orange),
                        ),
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
