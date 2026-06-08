import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'stock_loading_controller.dart';
import '../../data/models/models.dart';

class StockLoadingView extends GetView<StockLoadingController> {
  const StockLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minta Muat'),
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
                _buildDateCard(context),
                const SizedBox(height: 16),
                _buildAreaCard(context),
                const SizedBox(height: 16),
                _buildProductInputCard(context),
                const SizedBox(height: 16),
                _buildProductLinesList(context),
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
        border: Border(bottom: BorderSide(color: cs.outlineVariant.withAlpha(50))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() => Text(
                    'Sales: ${controller.salesName.value}',
                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  )),
              Obx(() => Text(
                    'Cabang: ${controller.branchCode.value}',
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  )),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Minta Muat',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
              Obx(() => Text(
                    'Kel: ${controller.kelilingan.value}',
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateCard(BuildContext context) {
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
              'Tanggal',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Obx(() => OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: cs.primary),
                  ),
                  onPressed: () => _selectDate(context),
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text(
                    controller.selectedDate.value.isNotEmpty
                        ? controller.selectedDate.value
                        : 'Pilih Tanggal...',
                    style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildAreaCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daerah / Area',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: controller.areaName.value,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Nama Daerah',
                prefixIcon: Icon(Icons.location_on_rounded),
                hintText: 'Masukkan nama daerah (max 100 karakter)',
                counterText: '',
              ),
              onChanged: (val) => controller.setAreaName(val),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInputCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final dusCtrl = TextEditingController();
    final pcsCtrl = TextEditingController();
    var selectedProduct = Rxn<ProdukModel>();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tambah Produk',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Product selection
            Obx(() => OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: cs.primary),
                  ),
                  onPressed: () => _showProductSearchSheet(context, selectedProduct),
                  icon: const Icon(Icons.inventory_2_rounded),
                  label: Text(
                    selectedProduct.value != null
                        ? selectedProduct.value!.nama
                        : 'Pilih Produk...',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: selectedProduct.value != null
                          ? FontWeight.w700
                          : FontWeight.normal,
                    ),
                  ),
                )),
            const SizedBox(height: 12),

            // Qty fields
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: dusCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Dus',
                      prefixIcon: Icon(Icons.all_inbox_rounded),
                      hintText: '0',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: pcsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pcs',
                      prefixIcon: Icon(Icons.view_in_ar_rounded),
                      hintText: '0',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Add button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: cs.secondary,
                foregroundColor: cs.onSecondary,
              ),
              onPressed: () {
                final product = selectedProduct.value;
                if (product == null) {
                  Get.snackbar('Input Invalid', 'Produk harus dipilih.');
                  return;
                }

                final dus = int.tryParse(dusCtrl.text) ?? 0;
                final pcs = int.tryParse(pcsCtrl.text) ?? 0;

                controller.addProductLine(product.idProd, dus, pcs);

                // Clear inputs
                selectedProduct.value = null;
                dusCtrl.clear();
                pcsCtrl.clear();
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Produk'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductLinesList(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Produk Muat',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Obx(() => Text(
                      '${controller.productLines.length} item',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    )),
              ],
            ),
            const Divider(height: 24),
            Obx(() {
              if (controller.productLines.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Belum ada produk ditambahkan',
                      style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.productLines.length,
                    separatorBuilder: (_, __) => const Divider(height: 12),
                    itemBuilder: (context, idx) {
                      final line = controller.productLines[idx];
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.getProductName(line.idprod),
                                  style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Dus: ${line.dus} | Pcs: ${line.pcs} | Tonage: ${line.tonage.toStringAsFixed(2)}',
                                  style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                            onPressed: () => controller.removeProductLine(idx),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  // Total tonage
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withAlpha(80),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Tonage',
                          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          controller.totalTonage.toStringAsFixed(2),
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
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
      onPressed: () => controller.saveRequest(),
      icon: const Icon(Icons.save_rounded, size: 24),
      label: const Text('Simpan Permintaan Muat'),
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
            if (controller.recapList.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada data minta muat hari ini',
                      style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.recapList.length,
              itemBuilder: (context, idx) {
                final item = controller.recapList[idx];
                final syncStatus = item.statusSync;
                final syncIcon = syncStatus == '1'
                    ? Icon(Icons.cloud_done_rounded, color: Colors.green[600], size: 20)
                    : Icon(Icons.cloud_off_rounded, color: cs.error, size: 20);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.local_shipping_rounded, color: cs.onPrimaryContainer),
                    ),
                    title: Text(
                      item.nonota,
                      style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Daerah: ${item.daerah} • ${item.details.length} produk',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    trailing: syncIcon,
                    onTap: () => _showRecapDetail(context, item),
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
  // DETAIL BOTTOM SHEET
  // ═══════════════════════════════════════════════════════════════

  void _showRecapDetail(BuildContext context, DataMintaMuat item) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            Text(
              'Detail Minta Muat',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),

            // Header info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(Icons.receipt_long_rounded, 'Nota: ${item.nonota}', cs, textTheme),
                    const SizedBox(height: 8),
                    _buildDetailRow(Icons.calendar_today_rounded, 'Tanggal: ${item.tanggal}', cs, textTheme),
                    const SizedBox(height: 8),
                    _buildDetailRow(Icons.location_on_rounded, 'Daerah: ${item.daerah}', cs, textTheme),
                    const SizedBox(height: 8),
                    _buildDetailRow(Icons.badge_rounded, 'Sales: ${item.sales}', cs, textTheme),
                    const SizedBox(height: 8),
                    _buildDetailRow(Icons.business_rounded, 'Cabang: ${item.cabang}', cs, textTheme),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Detail lines
            Text(
              'Produk (${item.details.length})',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 16),

            Expanded(
              child: item.details.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada data produk',
                        style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    )
                  : ListView.separated(
                      itemCount: item.details.length,
                      separatorBuilder: (_, __) => const Divider(height: 8),
                      itemBuilder: (context, idx) {
                        final detail = item.details[idx];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: cs.secondaryContainer,
                            child: Text(
                              '${idx + 1}',
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.onSecondaryContainer,
                              ),
                            ),
                          ),
                          title: Text(
                            controller.getProductName(detail.idprod),
                            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Dus: ${detail.dus} | Pcs: ${detail.pcs} | Tonage: ${detail.tonage.toStringAsFixed(2)}',
                            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        );
                      },
                    ),
            ),

            // Close button
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: cs.surfaceContainerHighest,
                foregroundColor: cs.onSurface,
              ),
              onPressed: () => Get.back(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  Widget _buildDetailRow(IconData icon, String text, ColorScheme cs, TextTheme textTheme) {
    return Row(
      children: [
        Icon(icon, size: 18, color: cs.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: textTheme.bodyMedium),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DATE PICKER
  // ═══════════════════════════════════════════════════════════════

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      controller.setDate(DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PRODUCT SEARCH SHEET
  // ═══════════════════════════════════════════════════════════════

  void _showProductSearchSheet(BuildContext context, Rxn<ProdukModel> selectedProduct) {
    final searchCtrl = TextEditingController();
    var filteredList = <ProdukModel>[].obs;
    filteredList.assignAll(controller.productList);

    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Text(
              'Cari Produk',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Ketik nama produk...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (val) {
                filteredList.assignAll(controller.productList
                    .where((p) => p.nama.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final p = filteredList[idx];
                      return ListTile(
                        title: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('ID: ${p.idProd} • Tonage: ${p.tonage} • Isi Peti: ${p.isipeti}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () {
                          selectedProduct.value = p;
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
}
