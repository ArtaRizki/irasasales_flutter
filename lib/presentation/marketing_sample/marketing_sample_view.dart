import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'marketing_sample_controller.dart';
import '../../data/models/models.dart';

class MarketingSampleView extends GetView<MarketingSampleController> {
  const MarketingSampleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sampel Marketing'),
        centerTitle: true,
        leading: Obx(() {
          if (controller.currentPage.value != 'menu') {
            return IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => controller.navigateTo('menu'),
            );
          }
          return IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Get.back(),
          );
        }),
      ),
      body: Obx(() {
        switch (controller.currentPage.value) {
          case 'create':
            return _buildCreatePage(context);
          case 'recap':
            return _buildRecapPage(context);
          case 'approved':
            return _buildApprovedPage(context);
          default:
            return _buildMenuPage(context);
        }
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SUBMENU PAGE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildMenuPage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Menu Sampel Marketing',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          _buildMenuCard(
            context,
            icon: Icons.add_circle_outline_rounded,
            title: 'Buat Permintaan Baru',
            subtitle: 'Ajukan sampel marketing untuk customer',
            color: cs.primary,
            onTap: () {
              controller.resetForm();
              controller.navigateTo('create');
            },
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            context,
            icon: Icons.list_alt_rounded,
            title: 'Rekap Permintaan',
            subtitle: 'Lihat semua permintaan hari ini',
            color: cs.secondary,
            onTap: () => controller.navigateTo('recap'),
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            context,
            icon: Icons.check_circle_outline_rounded,
            title: 'Permintaan Disetujui',
            subtitle: 'Lihat permintaan yang sudah approved',
            color: Colors.green,
            onTap: () => controller.navigateTo('approved'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(30),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: cs.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CREATE NEW REQUEST PAGE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildCreatePage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer Selection
                Card(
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
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Product Input
                Card(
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
                        _buildProductInputSection(context),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Item list
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Produk',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const Divider(height: 24),
                        _buildItemList(context),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Submit button
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: cs.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => controller.submitRequest(),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Kirim Permintaan'),
          ),
        ),
      ],
    );
  }

  Widget _buildProductInputSection(BuildContext context) {
    final selectedProduk = Rxn<ProdukModel>();
    final dusController = TextEditingController();
    final pcsController = TextEditingController();
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Product selector
        Obx(() => OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                side: BorderSide(color: cs.outline),
              ),
              onPressed: () => _showProductSearchSheet(context, selectedProduk),
              icon: const Icon(Icons.shopping_bag_rounded),
              label: Obx(() => Text(
                    selectedProduk.value != null ? selectedProduk.value!.nama : 'Pilih Produk...',
                  )),
            )),
        const SizedBox(height: 12),

        // Qty inputs
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: dusController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Dus',
                  prefixIcon: Icon(Icons.inventory_2_rounded),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: pcsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pcs',
                  prefixIcon: Icon(Icons.widgets_rounded),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Add button
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
            side: BorderSide(color: cs.primary),
          ),
          onPressed: () {
            final produk = selectedProduk.value;
            if (produk == null) {
              Get.snackbar('Info', 'Pilih produk terlebih dahulu.');
              return;
            }
            final dus = int.tryParse(dusController.text) ?? 0;
            final pcs = int.tryParse(pcsController.text) ?? 0;
            if (dus <= 0 && pcs <= 0) {
              Get.snackbar('Info', 'Masukkan jumlah dus atau pcs.');
              return;
            }
            controller.addItem(produk.idProd, dus, pcs);
            dusController.clear();
            pcsController.clear();
            selectedProduk.value = null;
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Produk'),
        ),
      ],
    );
  }

  Widget _buildItemList(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      if (controller.items.isEmpty) {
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
        itemCount: controller.items.length,
        separatorBuilder: (_, __) => const Divider(height: 8),
        itemBuilder: (context, idx) {
          final item = controller.items[idx];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              item['nama_produk'] ?? '',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Dus: ${item['dus']} • Pcs: ${item['pcs']}',
              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: cs.error),
              onPressed: () => controller.removeItem(idx),
            ),
          );
        },
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP PAGE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildRecapPage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      if (controller.recapList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_rounded, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
              const SizedBox(height: 16),
              Text(
                'Belum ada permintaan hari ini',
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
          final status = item['status']?.toString() ?? 'pending';

          return Card(
            elevation: 1,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                item['customer']?.toString() ?? '-',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'Nota: ${item['nonota'] ?? '-'}',
                    style: textTheme.bodySmall,
                  ),
                  Text(
                    'Waktu: ${item['created_at'] ?? '-'}',
                    style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              trailing: _buildStatusChip(context, status),
            ),
          );
        },
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // APPROVED PAGE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildApprovedPage(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: controller.loadRecapApproved(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data ?? [];
        if (data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                const SizedBox(height: 16),
                Text(
                  'Belum ada permintaan disetujui',
                  style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (context, idx) {
            final item = data[idx];
            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  item['customer']?.toString() ?? '-',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Nota: ${item['nonota'] ?? '-'}', style: textTheme.bodySmall),
                    Text(
                      'Tanggal: ${item['tanggal'] ?? '-'}',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
                trailing: _buildStatusChip(context, 'approved'),
              ),
            );
          },
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildStatusChip(BuildContext context, String status) {
    Color chipColor;
    String label;

    switch (status.toLowerCase()) {
      case 'approved':
        chipColor = Colors.green;
        label = 'Disetujui';
        break;
      case 'rejected':
        chipColor = Colors.red;
        label = 'Ditolak';
        break;
      default:
        chipColor = Colors.orange;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withAlpha(100)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: chipColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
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
            Text('Cari Customer', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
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
                        subtitle: Text('ID: ${c.idCust}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () {
                          controller.selectedCustomer.value = c;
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

  void _showProductSearchSheet(BuildContext context, Rxn<ProdukModel> selectedProduk) {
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
            Text('Cari Produk', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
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
                        subtitle: Text('ID: ${p.idProd} • Isi/Peti: ${p.isipeti}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () {
                          selectedProduk.value = p;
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
