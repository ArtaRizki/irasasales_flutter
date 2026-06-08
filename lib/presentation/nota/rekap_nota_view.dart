import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'rekap_nota_controller.dart';
import '../../app/routes.dart';

class RekapNotaView extends GetView<RekapNotaController> {
  const RekapNotaView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekap Nota'),
        centerTitle: true,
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Top row: Total Netto & Total Nota
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMetricCard(
                        title: 'Total Netto',
                        valueWidget: Obx(() => Text(
                              NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                                  .format(controller.totalNetto.value),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            )),
                        gradientColors: [cs.primary, cs.primary.withAlpha(200)],
                        icon: Icons.monetization_on_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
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
                        gradientColors: [const Color(0xFF2E7D32), const Color(0xFF4CAF50)],
                        icon: Icons.receipt_long_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Bottom row: Tunai, EDC, Transfer, Poin (Broken down in small chips or row)
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: cs.outlineVariant.withAlpha(80)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _PaymentMetricItem(
                          label: 'Tunai',
                          valueObs: controller.totalTunai,
                          icon: Icons.money_rounded,
                          color: Colors.orange,
                        ),
                        _VerticalDivider(),
                        _PaymentMetricItem(
                          label: 'EDC',
                          valueObs: controller.totalEDC,
                          icon: Icons.credit_card_rounded,
                          color: Colors.blue,
                        ),
                        _VerticalDivider(),
                        _PaymentMetricItem(
                          label: 'Transfer',
                          valueObs: controller.totalTransfer,
                          icon: Icons.account_balance_rounded,
                          color: Colors.purple,
                        ),
                        _VerticalDivider(),
                        _PaymentMetricItem(
                          label: 'Poin',
                          valueObs: controller.totalPoin,
                          icon: Icons.stars_rounded,
                          color: cs.tertiary,
                          isCurrency: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Header Section ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Nota Penjualan',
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

          // ── Invoice List ────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.invoicesList.isEmpty) {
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
                        child: Icon(Icons.receipt_outlined, color: cs.primary, size: 36),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum Ada Nota Penjualan',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Transaksi untuk hari ini kosong.',
                        style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: controller.invoicesList.length,
                itemBuilder: (context, index) {
                  final invoice = controller.invoicesList[index];
                  final nonota = invoice['nonota']?.toString() ?? '';
                  final isConfirmed = controller.confirmedInvoices[nonota] ?? false;

                  return _InvoiceListItem(
                    invoice: invoice,
                    isConfirmed: isConfirmed,
                    onCancel: () => _showCancelDialog(context, nonota),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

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
    final cs = Theme.of(context).colorScheme;
    final passwordController = TextEditingController();
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: cs.error),
            const SizedBox(width: 8),
            const Text('Batalkan Nota'),
          ],
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Konfirmasi pembatalan untuk nota $nonota.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password Otorisasi',
                    hintText: 'Masukkan password Anda',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Password wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: reasonController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Alasan Pembatalan',
                    hintText: 'Tuliskan alasan pembatalan...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.info_outline_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Alasan pembatalan wajib diisi';
                    }
                    return null;
                  },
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
              backgroundColor: cs.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() == true) {
                final password = passwordController.text;
                final reason = reasonController.text;
                try {
                  Get.back(); // close dialog
                  Get.dialog(
                    const Center(child: CircularProgressIndicator()),
                    barrierDismissible: false,
                  ); // show loading indicator
                  final success = await controller.cancelInvoice(nonota, reason, password);
                  Get.back(); // close loading indicator

                  if (success) {
                    Get.snackbar(
                      'Sukses',
                      'Nota $nonota berhasil dibatalkan.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );
                  }
                } catch (e) {
                  Get.back(); // close loading indicator if any
                  Get.snackbar(
                    'Gagal',
                    e.toString(),
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: cs.error,
                    colorText: Colors.white,
                  );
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

class _PaymentMetricItem extends StatelessWidget {
  final String label;
  final RxInt valueObs;
  final IconData icon;
  final Color color;
  final bool isCurrency;

  const _PaymentMetricItem({
    required this.label,
    required this.valueObs,
    required this.icon,
    required this.color,
    this.isCurrency = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: Colors.grey, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Obx(() {
          final val = valueObs.value;
          final txt = isCurrency
              ? NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0).format(val)
              : '$val';
          return Text(
            txt,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          );
        }),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: Colors.grey.withAlpha(50),
    );
  }
}

class _InvoiceListItem extends StatelessWidget {
  final Map<String, dynamic> invoice;
  final bool isConfirmed;
  final VoidCallback onCancel;

  const _InvoiceListItem({
    required this.invoice,
    required this.isConfirmed,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final nonota = invoice['nonota']?.toString() ?? '';
    final customer = invoice['customer']?.toString() ?? '';
    final daerah = invoice['daerah']?.toString() ?? '';
    final waktuAwal = invoice['waktu_awal']?.toString() ?? '';
    final keterangan = invoice['keterangan']?.toString() ?? '';

    final isCancelled = keterangan.startsWith('<!--Batal-->') || keterangan.contains('<!--Batal-->');
    final isSynced = invoice['statusSync'] == '1';
    final isTidakAmbil = nonota == 'TIDAKAMBIL';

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
    } else if (isTidakAmbil) {
      statusColor = Colors.orange;
      statusText = 'Tidak Ambil';
      statusIcon = Icons.do_not_disturb_on_rounded;
    }

    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final String nominalDisplay = currencyFormat.format(invoice['totalTransaksi'] ?? 0);

    // Parse displays for payment methods
    final caraBayar = invoice['caraBayar']?.toString() ?? '';
    final caraBayar2 = invoice['caraBayar2']?.toString() ?? '';
    String paymentDisplay = caraBayar;
    if (caraBayar2.isNotEmpty && caraBayar2 != '0') {
      paymentDisplay += ' + $caraBayar2';
    }
    if (paymentDisplay == '0') {
      paymentDisplay = 'Tempo';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Get.toNamed(
            AppRoutes.rinciNota,
            arguments: {
              'nonota': nonota,
              'customer': customer,
              'tanggal': invoice['tgl']?.toString() ?? '',
              'id_cust': invoice['id_cust']?.toString() ?? '',
              'daerah': daerah,
              'waktu': waktuAwal,
              'isCancelled': isCancelled,
              'totalTransaksi': invoice['totalTransaksi'] ?? 0,
              'diskon': invoice['diskon'] ?? '0',
              'bayartunai': invoice['bayartunai'] ?? 0,
              'bayarbank': invoice['bayarbank'] ?? 0,
              'bayartransfer': invoice['bayartransfer'] ?? 0,
              'poin': invoice['totalpoin'] ?? 0,
              'isConfirmed': isConfirmed,
            },
          );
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
                    nonota,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  Row(
                    children: [
                      // Confirmed by Driver Checkmark Badge
                      if (!isCancelled && !isTidakAmbil) ...[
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
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      // General Sync / Cancel Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withAlpha(80)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, color: statusColor, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                customer,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Daerah: $daerah • ${waktuAwal.length > 16 ? waktuAwal.substring(11, 16) : waktuAwal}',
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
                        'Total Transaksi ($paymentDisplay)',
                        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isTidakAmbil ? '-' : nominalDisplay,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (!isTidakAmbil && !isCancelled)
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
                                '${invoice['totalpoin'] ?? 0} Poin',
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.tertiary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!isCancelled && !isSynced && !isConfirmed) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                          tooltip: 'Batalkan Nota',
                          onPressed: onCancel,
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
