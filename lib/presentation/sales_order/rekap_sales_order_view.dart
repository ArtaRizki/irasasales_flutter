import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'rekap_sales_order_controller.dart';
import '../../app/routes.dart';

class RekapSalesOrderView extends GetView<RekapSalesOrderController> {
  const RekapSalesOrderView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekap Sales Order'),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
                icon: controller.isSyncing.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.sync_rounded),
                tooltip: 'Sinkronisasi',
                onPressed: controller.isSyncing.value
                    ? null
                    : () => controller.syncUnsyncedOrders(),
              )),
        ],
      ),
      body: Column(
        children: [
          // ── Date Selector ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              border: Border(bottom: BorderSide(color: cs.outlineVariant.withAlpha(50))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 20, color: cs.primary),
                      const SizedBox(width: 8),
                      Obx(() => Text(
                            controller.formattedDisplayDate,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          )),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _selectDate(context),
                  icon: const Icon(Icons.edit_calendar_rounded, size: 18),
                  label: const Text('Pilih Tanggal'),
                ),
              ],
            ),
          ),

          // ── Summary Cards ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryMetricCard(
                    title: 'Total Nota',
                    valueWidget: Obx(() => Text(
                          '${controller.totalNota.value}',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        )),
                    gradientColors: [cs.primary, cs.primary.withAlpha(200)],
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryMetricCard(
                    title: 'Total Poin',
                    valueWidget: Obx(() => Text(
                          '${controller.totalPoin.value}',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        )),
                    gradientColors: [cs.tertiary, cs.tertiary.withAlpha(200)],
                    icon: Icons.stars_rounded,
                  ),
                ),
              ],
            ),
          ),

          // ── Header Section ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Sales Order',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                Obx(() => Text(
                      'Kendaraan: ${controller.noKendaraan.value.isEmpty ? "-" : controller.noKendaraan.value}',
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    )),
              ],
            ),
          ),

          // ── Order List ──────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.ordersList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: cs.primary.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.shopping_bag_outlined, color: cs.primary, size: 36),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum Ada Sales Order',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Silakan buat SO baru menggunakan tombol +',
                        style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: controller.ordersList.length,
                itemBuilder: (context, index) {
                  final order = controller.ordersList[index];
                  return _OrderListItem(
                    order: order,
                    onDelete: () => _confirmDelete(context, order['nonota']),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(
            AppRoutes.salesOrderEntry,
            arguments: {
              'tanggal': controller.formattedSelectedDate,
              'kendaraan': controller.noKendaraan.value,
            },
          );
        },
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Theme.of(context).colorScheme.primary,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.updateDate(picked);
    }
  }

  void _confirmDelete(BuildContext context, String nonota) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Batalkan Nota'),
        content: Text('Apakah Anda yakin ingin membatalkan nota $nonota?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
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

class _SummaryMetricCard extends StatelessWidget {
  final String title;
  final Widget valueWidget;
  final List<Color> gradientColors;
  final IconData icon;

  const _SummaryMetricCard({
    required this.title,
    required this.valueWidget,
    required this.gradientColors,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withAlpha(80),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            bottom: -8,
            child: Icon(
              icon,
              size: 56,
              color: Colors.white.withAlpha(40),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              valueWidget,
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderListItem extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onDelete;

  const _OrderListItem({
    required this.order,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isCancelled = order['keterangan'] == '<!--Batal-->';
    final isSynced = order['statusSync'] == '1';
    final isNotAmbil = order['nonota'] == 'TIDAKAMBIL';
    
    Color statusColor = Colors.blue;
    String statusText = 'Siap Sinkron';
    IconData statusIcon = Icons.cloud_upload_rounded;

    if (isCancelled) {
      statusColor = cs.error;
      statusText = 'Batal';
      statusIcon = Icons.cancel_rounded;
    } else if (isSynced) {
      statusColor = Colors.green;
      statusText = 'Terkirim';
      statusIcon = Icons.cloud_done_rounded;
    } else if (isNotAmbil) {
      statusColor = Colors.orange;
      statusText = 'Tidak Ambil';
      statusIcon = Icons.do_not_disturb_on_rounded;
    }

    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final String nominalDisplay = currencyFormat.format(order['totalBayar'] ?? 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Open Detail Order screen if needed
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order['nonota'] ?? '',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withAlpha(80), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order['customer'] ?? '',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Daerah: ${order['daerah'] ?? ""} • ${order['waktu_awal'] ?? ""}',
                style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const Divider(height: 24, thickness: 0.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Bayar',
                        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isNotAmbil ? '-' : nominalDisplay,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (!isNotAmbil && !isCancelled)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: cs.tertiary.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.stars_rounded, color: cs.tertiary, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                '${order['totalpoin'] ?? 0} Poin',
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.tertiary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!isCancelled && !isSynced) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                          tooltip: 'Batalkan SO',
                          onPressed: onDelete,
                        ),
                      ]
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
