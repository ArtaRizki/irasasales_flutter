import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../app/routes.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_table_header.dart';
import 'rekap_sales_order_controller.dart';

/// Rekap Sales Order screen matching native layout.
///
/// NativeToolbar + subtitle + date filter + NativeTableHeader + scrollable list
/// with single-choice selection highlight (bg_key = Color(0xFFE8F5E9)).
///
/// Requirements: 12.1, 12.2, 12.3, 12.4, 16.1, 16.2, 16.4
class RekapSalesOrderView extends GetView<RekapSalesOrderController> {
  const RekapSalesOrderView({super.key});

  /// bg_key selection highlight color matching native selector.
  static const Color _selectionHighlight = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.ordersList.isEmpty && controller.isSyncing.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildMainView(context);
      }),
    );
  }

  Widget _buildMainView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Rekap Sales Order',
      scrollable: false,
      headingWidget: _buildFilterSection(context),
      tableWidget: Expanded(child: _buildTableSection(context)),
      summaryWidget: _buildSummaryFooter(),
      buttonBar: _buildButtonBar(context),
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
          Obx(() => controller.isSyncing.value
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child:
                      CircularProgressIndicator(strokeWidth: 2),
                )
              : SizedBox(
                  height: 28,
                  child: ElevatedButton(
                    onPressed: () => controller.syncUnsyncedOrders(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NativeColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('Sync', style: TextStyle(fontSize: 12)),
                  ),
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
            if (controller.ordersList.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada Sales Order',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 555, // sum of column widths
                child: _OrderListView(
                  orders: controller.ordersList,
                  onDelete: (nonota) => _confirmDelete(context, nonota),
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
                'Kend: ${controller.noKendaraan.value.isEmpty ? "-" : controller.noKendaraan.value}',
                style: NativeFonts.summaryText(),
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
            onPressed: () {
              Get.toNamed(
                AppRoutes.salesOrderEntry,
                arguments: {
                  'tanggal': controller.formattedSelectedDate,
                  'kendaraan': controller.noKendaraan.value,
                },
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tambah SO'),
          ),
        ],
      ),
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

  void _confirmDelete(BuildContext context, String nonota) {
    Get.dialog(
      AlertDialog(
        title: const Text('Batalkan Nota'),
        content: Text('Apakah Anda yakin ingin membatalkan nota $nonota?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Get.back();
              controller.deleteOrder(nonota);
            },
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
  }
}

/// Stateful list with single-choice selection (bg_key highlight).
class _OrderListView extends StatefulWidget {
  final List<Map<String, dynamic>> orders;
  final void Function(String nonota) onDelete;

  const _OrderListView({required this.orders, required this.onDelete});

  @override
  State<_OrderListView> createState() => _OrderListViewState();
}

class _OrderListViewState extends State<_OrderListView> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.orders.length,
      itemBuilder: (context, index) {
        final order = widget.orders[index];
        final isSelected = _selectedIndex == index;

        final isCancelled = order['keterangan'] == '<!--Batal-->';
        final isSynced = order['statusSync'] == '1';
        final isNotAmbil = order['nonota'] == 'TIDAKAMBIL';

        String statusText = 'Pending';
        if (isCancelled) {
          statusText = 'Batal';
        } else if (isSynced) {
          statusText = 'Synced';
        } else if (isNotAmbil) {
          statusText = 'Tdk Ambil';
        }

        final currencyFormat =
            NumberFormat('#,###', 'id_ID');
        final totalBayar = (order['totalBayar'] as num? ?? 0).toInt();

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedIndex = isSelected ? null : index;
            });
          },
          onLongPress: () {
            if (!isCancelled && !isSynced) {
              widget.onDelete(order['nonota'] ?? '');
            }
          },
          child: Container(
            color: isSelected
                ? RekapSalesOrderView._selectionHighlight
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
                    order['nonota'] ?? '',
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    order['customer'] ?? '',
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    order['daerah'] ?? '',
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    isNotAmbil ? '-' : currencyFormat.format(totalBayar),
                    style: NativeFonts.summaryText(),
                    textAlign: TextAlign.right,
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Text(
                    '${order['totalpoin'] ?? 0}',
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
