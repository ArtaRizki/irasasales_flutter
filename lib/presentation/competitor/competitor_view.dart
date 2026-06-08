import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'competitor_controller.dart';
import '../../data/models/models.dart';

class CompetitorView extends GetView<CompetitorController> {
  const CompetitorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Kompetitor'),
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
                icon: Icon(
                  controller.isRecapView.value
                      ? Icons.add_circle_outline_rounded
                      : Icons.list_alt_rounded,
                ),
                tooltip: controller.isRecapView.value ? 'Entry Baru' : 'Rekap',
                onPressed: () => controller.toggleView(),
              )),
        ],
      ),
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
    return Column(
      children: [
        _buildHeaderInfo(context),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCustomerCard(context),
                const SizedBox(height: 16),
                _buildInputCard(context),
                const SizedBox(height: 16),
                _buildSaveButton(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderInfo(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border:
            Border(bottom: BorderSide(color: cs.outlineVariant.withAlpha(50))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() => Text(
                    'Sales: ${controller.salesName.value}',
                    style: textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  )),
              Obx(() => Text(
                    'Kendaraan: ${controller.noKendaraan.value}',
                    style: textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant),
                  )),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Kompetitor',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
              Obx(() => Text(
                    'Tanggal: ${controller.selectedDate.value}',
                    style: textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih Customer',
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final selectedCust = controller.selectedCustomer.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: cs.primary),
                ),
                onPressed: () => _showCustomerSearchSheet(context),
                icon: const Icon(Icons.person_search_rounded),
                label: Text(
                  selectedCust != null
                      ? selectedCust.nama
                      : 'Pilih Customer...',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: selectedCust != null
                        ? FontWeight.w700
                        : FontWeight.normal,
                  ),
                ),
              );
            }),
            Obx(() {
              final cust = controller.selectedCustomer.value;
              if (cust == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'ID: ${cust.idCust} • Daerah: ${cust.daerah}',
                  style:
                      textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final productNameCtrl = TextEditingController(
      text: controller.productName.value,
    );
    final priceCtrl = TextEditingController(
      text: controller.price.value > 0 ? controller.price.value.toString() : '',
    );
    final qtyCtrl = TextEditingController(
      text: controller.quantity.value > 0
          ? controller.quantity.value.toString()
          : '',
    );

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Produk Kompetitor',
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Product name
            TextFormField(
              controller: productNameCtrl,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Nama Produk Kompetitor *',
                prefixIcon: Icon(Icons.shopping_bag_rounded),
                counterText: '',
                hintText: 'Maks 100 karakter',
              ),
              onChanged: (val) => controller.productName.value = val,
            ),
            const SizedBox(height: 12),

            // Price
            TextFormField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _MaxValueInputFormatter(999999999),
              ],
              decoration: const InputDecoration(
                labelText: 'Harga *',
                prefixIcon: Icon(Icons.attach_money_rounded),
                hintText: '0 - 999.999.999',
              ),
              onChanged: (val) =>
                  controller.price.value = int.tryParse(val) ?? 0,
            ),
            const SizedBox(height: 12),

            // Quantity
            TextFormField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _MaxValueInputFormatter(99999),
              ],
              decoration: const InputDecoration(
                labelText: 'Qty',
                prefixIcon: Icon(Icons.inventory_2_rounded),
                hintText: '0 - 99.999',
              ),
              onChanged: (val) =>
                  controller.quantity.value = int.tryParse(val) ?? 0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: () => controller.saveCompetitor(),
      icon: const Icon(Icons.save_rounded, size: 24),
      label: const Text('Simpan Data Kompetitor'),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP VIEW
  // ═══════════════════════════════════════════════════════════════

  Widget _buildRecapView(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        _buildHeaderInfo(context),
        Expanded(
          child: Obx(() {
            if (controller.competitorRecap.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded,
                        size: 64,
                        color: cs.onSurfaceVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada data kompetitor hari ini',
                      style: textTheme.bodyLarge
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.competitorRecap.length,
              itemBuilder: (context, idx) {
                final item = controller.competitorRecap[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.storefront_rounded,
                          color: cs.onPrimaryContainer),
                    ),
                    title: Text(
                      item.customer,
                      style: textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item.produk} • Rp ${_formatNumber(item.harga)} • Qty: ${item.qty}',
                      style: textTheme.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showDetailDialog(context, item),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // FULL-SCREEN DETAIL VIEW
  // ═══════════════════════════════════════════════════════════════

  void _showDetailDialog(BuildContext context, DataKompetitor item) {
    Get.dialog(
      Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Detail Kompetitor'),
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Get.back(),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                  context,
                  icon: Icons.person_rounded,
                  label: 'Customer',
                  value: item.customer,
                ),
                const Divider(height: 24),
                _buildDetailRow(
                  context,
                  icon: Icons.shopping_bag_rounded,
                  label: 'Produk Kompetitor',
                  value: item.produk,
                ),
                const Divider(height: 24),
                _buildDetailRow(
                  context,
                  icon: Icons.attach_money_rounded,
                  label: 'Harga',
                  value: 'Rp ${_formatNumber(item.harga)}',
                ),
                const Divider(height: 24),
                _buildDetailRow(
                  context,
                  icon: Icons.inventory_2_rounded,
                  label: 'Qty',
                  value: item.qty.toString(),
                ),
                const Divider(height: 24),
                _buildDetailRow(
                  context,
                  icon: Icons.calendar_today_rounded,
                  label: 'Tanggal',
                  value: item.tanggal,
                ),
                const Divider(height: 24),
                _buildDetailRow(
                  context,
                  icon: Icons.badge_rounded,
                  label: 'Sales Rep',
                  value: item.sales,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: cs.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style:
                    textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style:
                    textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CUSTOMER SEARCH SHEET
  // ═══════════════════════════════════════════════════════════════

  void _showCustomerSearchSheet(BuildContext context) {
    final searchCtrl = TextEditingController();
    var filteredList = <CustomerModel>[].obs;
    filteredList.assignAll(controller.customerList);

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Text(
              'Cari Customer',
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Ketik nama customer...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (val) {
                filteredList.assignAll(controller.customerList.where(
                    (c) => c.nama.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final c = filteredList[idx];
                      return ListTile(
                        title: Text(c.nama,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle:
                            Text('ID: ${c.idCust} • Daerah: ${c.daerah}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 16),
                        onTap: () {
                          controller.onCustomerChanged(c);
                          Get.back();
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

/// Input formatter that limits numeric input to a maximum value.
class _MaxValueInputFormatter extends TextInputFormatter {
  final int maxValue;

  _MaxValueInputFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final intValue = int.tryParse(newValue.text);
    if (intValue == null) return oldValue;
    if (intValue > maxValue) return oldValue;
    return newValue;
  }
}
