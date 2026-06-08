import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'gift_controller.dart';
import '../../data/models/models.dart';

class GiftView extends GetView<GiftController> {
  const GiftView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hadiah'),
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
                _buildGiftInputCard(context),
                const SizedBox(height: 16),
                _buildGiftItemsList(context),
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
                'Hadiah',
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

  Widget _buildGiftInputCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final itemNameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tambah Item Hadiah',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Item name
            TextFormField(
              controller: itemNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Item Hadiah',
                prefixIcon: Icon(Icons.card_giftcard_rounded),
                hintText: 'Masukkan nama item...',
              ),
            ),
            const SizedBox(height: 12),

            // Quantity
            TextFormField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Qty (min 1)',
                prefixIcon: Icon(Icons.numbers_rounded),
                hintText: '1',
              ),
            ),
            const SizedBox(height: 16),

            // Add item button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: cs.secondary,
                foregroundColor: cs.onSecondary,
              ),
              onPressed: () {
                final itemName = itemNameCtrl.text.trim();
                final qty = int.tryParse(qtyCtrl.text) ?? 0;

                if (itemName.isEmpty) {
                  Get.snackbar('Input Invalid', 'Nama item hadiah harus diisi.');
                  return;
                }
                if (qty < 1) {
                  Get.snackbar('Input Invalid', 'Qty harus minimal 1.');
                  return;
                }

                controller.addGiftItem(itemName, qty);

                // Clear inputs
                itemNameCtrl.clear();
                qtyCtrl.clear();
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Item'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGiftItemsList(BuildContext context) {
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
                  'Daftar Item Hadiah',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Obx(() => Text(
                      '${controller.giftItems.length} item',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    )),
              ],
            ),
            const Divider(height: 24),
            Obx(() {
              if (controller.giftItems.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Belum ada item hadiah ditambahkan',
                      style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.giftItems.length,
                separatorBuilder: (_, __) => const Divider(height: 12),
                itemBuilder: (context, idx) {
                  final item = controller.giftItems[idx];
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['item'] as String,
                              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Qty: ${item['qty']}',
                              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                        onPressed: () => controller.removeGiftItem(idx),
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
      onPressed: () => controller.saveGift(),
      icon: const Icon(Icons.save_rounded, size: 24),
      label: const Text('Simpan Hadiah'),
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
            if (controller.giftRecap.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada data hadiah hari ini',
                      style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.giftRecap.length,
              itemBuilder: (context, idx) {
                final item = controller.giftRecap[idx];
                final syncStatus = item['status_sync'] as String;
                final syncIcon = syncStatus == '1'
                    ? Icon(Icons.cloud_done_rounded, color: Colors.green[600], size: 20)
                    : Icon(Icons.cloud_off_rounded, color: cs.error, size: 20);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.card_giftcard_rounded, color: cs.onPrimaryContainer),
                    ),
                    title: Text(
                      item['customer'] as String,
                      style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item['item_count']} item hadiah',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    trailing: syncIcon,
                    onTap: () => _showGiftDetail(context, item['idcust'] as String, item['customer'] as String),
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
  // DETAIL VIEW (Full-screen bottom sheet)
  // ═══════════════════════════════════════════════════════════════

  void _showGiftDetail(BuildContext context, String idcust, String customerName) async {
    final details = await controller.loadGiftDetail(idcust);

    if (!context.mounted) return;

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
              'Detail Hadiah',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),

            // Customer info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person_rounded, size: 18, color: cs.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Customer: $customerName',
                          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 18, color: cs.primary),
                        const SizedBox(width: 8),
                        Obx(() => Text(
                              'Tanggal: ${controller.selectedDate.value}',
                              style: textTheme.bodyMedium,
                            )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.badge_rounded, size: 18, color: cs.primary),
                        const SizedBox(width: 8),
                        Obx(() => Text(
                              'Sales: ${controller.salesName.value}',
                              style: textTheme.bodyMedium,
                            )),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Items list header
            Text(
              'Item Hadiah (${details.length})',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 16),

            // Items list
            Expanded(
              child: details.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada data',
                        style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    )
                  : ListView.separated(
                      itemCount: details.length,
                      separatorBuilder: (_, __) => const Divider(height: 8),
                      itemBuilder: (context, idx) {
                        final gift = details[idx];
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
                            gift.item,
                            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          trailing: Text(
                            'Qty: ${gift.qty}',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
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

  // ═══════════════════════════════════════════════════════════════
  // SEARCH SHEET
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
}
