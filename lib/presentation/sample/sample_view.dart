import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'sample_controller.dart';
import '../../data/models/models.dart';

class SampleView extends GetView<SampleController> {
  const SampleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sampel Produk'),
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
                _buildProductInputCard(context),
                const SizedBox(height: 16),
                _buildSampleItemsList(context),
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
                    'Kendaraan: ${controller.noKendaraan.value}',
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  )),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Sampel',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
              ),
              Obx(() => Text(
                    'Tanggal: ${controller.selectedDate.value}',
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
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
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final selectedCust = controller.selectedCustomer.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: cs.primary),
                ),
                onPressed: () => _showCustomerSearchSheet(context),
                icon: const Icon(Icons.person_search_rounded),
                label: Text(
                  selectedCust != null ? selectedCust.nama : 'Pilih Customer...',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: selectedCust != null ? FontWeight.w700 : FontWeight.normal,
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
                  style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInputCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final produkIdCtrl = TextEditingController();
    final dusCtrl = TextEditingController();
    final pcsCtrl = TextEditingController();
    final expDateCtrl = TextEditingController();
    final kodeProdCtrl = TextEditingController();
    var selectedProduk = Rxn<ProdukModel>();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tambah Produk Sampel',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Product selection button
            Obx(() {
              final prod = selectedProduk.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: cs.primary),
                ),
                onPressed: () => _showProductSearchSheet(
                  context,
                  onSelected: (product) {
                    selectedProduk.value = product;
                    produkIdCtrl.text = product.idProd;
                  },
                ),
                icon: const Icon(Icons.shopping_bag_rounded),
                label: Text(
                  prod != null ? prod.nama : 'Pilih Produk...',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: prod != null ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),

            // Qty Dus & Pcs
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: dusCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Qty (Dus)',
                      prefixIcon: Icon(Icons.inventory_2_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: pcsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Qty (Pcs)',
                      prefixIcon: Icon(Icons.widgets_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Expiry date
            TextFormField(
              controller: expDateCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal Expired',
                prefixIcon: Icon(Icons.calendar_today_rounded),
                hintText: 'DD/MM/YYYY',
              ),
              readOnly: true,
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 90)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (picked != null) {
                  expDateCtrl.text =
                      '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                }
              },
            ),
            const SizedBox(height: 12),

            // Production code
            TextFormField(
              controller: kodeProdCtrl,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Kode Produksi',
                prefixIcon: Icon(Icons.qr_code_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),

            // Add product button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: cs.secondary,
                foregroundColor: cs.onSecondary,
              ),
              onPressed: () {
                final prodId = produkIdCtrl.text.trim();
                final dus = int.tryParse(dusCtrl.text) ?? 0;
                final pcs = int.tryParse(pcsCtrl.text) ?? 0;
                final expDate = expDateCtrl.text.trim();
                final kodeProd = kodeProdCtrl.text.trim();

                if (prodId.isEmpty) {
                  Get.snackbar('Input Invalid', 'Silakan pilih produk.');
                  return;
                }

                controller.addSampleItem(prodId, dus, pcs, expDate, kodeProd);

                // Clear inputs
                selectedProduk.value = null;
                produkIdCtrl.clear();
                dusCtrl.clear();
                pcsCtrl.clear();
                expDateCtrl.clear();
                kodeProdCtrl.clear();
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Produk'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSampleItemsList(BuildContext context) {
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
                  'Daftar Produk Sampel',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Obx(() => Text(
                      '${controller.sampleItems.length} item',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    )),
              ],
            ),
            const Divider(height: 24),
            Obx(() {
              if (controller.sampleItems.isEmpty) {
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

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.sampleItems.length,
                separatorBuilder: (_, __) => const Divider(height: 12),
                itemBuilder: (context, idx) {
                  final item = controller.sampleItems[idx];
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.produkNama,
                              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Dus: ${item.dus} • Pcs: ${item.pcs}',
                              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                            ),
                            if (item.expDate.isNotEmpty || item.kodeProduksi.isNotEmpty)
                              Text(
                                'Exp: ${item.expDate.isEmpty ? "-" : item.expDate} • Kode: ${item.kodeProduksi.isEmpty ? "-" : item.kodeProduksi}',
                                style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                        onPressed: () => controller.removeSampleItem(idx),
                      ),
                    ],
                  );
                },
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
      onPressed: () => controller.saveSample(),
      icon: const Icon(Icons.save_rounded, size: 24),
      label: const Text('Simpan Sampel'),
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
            if (controller.sampleRecap.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada data sampel hari ini',
                      style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.sampleRecap.length,
              itemBuilder: (context, idx) {
                final item = controller.sampleRecap[idx];
                final syncIcon = item.statusSync == '1'
                    ? Icon(Icons.cloud_done_rounded, color: Colors.green[600], size: 20)
                    : Icon(Icons.cloud_off_rounded, color: cs.error, size: 20);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.science_rounded, color: cs.onPrimaryContainer),
                    ),
                    title: Text(
                      item.customer,
                      style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Nota: ${item.nonota} • ${item.totalTransaksi} produk',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    trailing: syncIcon,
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
  // SEARCH SHEETS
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
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Text(
              'Cari Customer',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Ketik nama customer...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (val) {
                filteredList.assignAll(controller.customerList
                    .where((c) => c.nama.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final c = filteredList[idx];
                      return ListTile(
                        title: Text(c.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('ID: ${c.idCust} • Daerah: ${c.daerah}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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

  void _showProductSearchSheet(
    BuildContext context, {
    required void Function(ProdukModel) onSelected,
  }) {
    final searchCtrl = TextEditingController();
    var filteredList = <ProdukModel>[].obs;
    filteredList.assignAll(controller.produkList);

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
                filteredList.assignAll(controller.produkList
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
                        subtitle: Text('ID: ${p.idProd} • Kategori: ${p.kategori}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () {
                          onSelected(p);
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
