import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'calculator_controller.dart';
import '../../data/models/models.dart';

class CalculatorView extends GetView<CalculatorController> {
  const CalculatorView({super.key});

  static final _currencyFormat = NumberFormat('#,###', 'id_ID');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator'),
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
                _buildItemsList(context),
                const SizedBox(height: 16),
                _buildTotalsCard(context),
                const SizedBox(height: 16),
                _buildActionButtons(context),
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
                'Kalkulator',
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

    final qtyCtrl = TextEditingController();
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
                    side: BorderSide(color: cs.secondary),
                  ),
                  onPressed: () => _showProductSearchSheet(context, selectedProduct),
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: Text(
                    selectedProduct.value != null
                        ? selectedProduct.value!.nama
                        : 'Pilih Produk...',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight:
                          selectedProduct.value != null ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                )),
            const SizedBox(height: 12),

            // Qty and Pcs inputs
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Qty (Dus)',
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
                      prefixIcon: Icon(Icons.widgets_outlined),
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
                  Get.snackbar('Input Invalid', 'Silakan pilih produk.');
                  return;
                }

                final qty = int.tryParse(qtyCtrl.text) ?? 0;
                final pcs = int.tryParse(pcsCtrl.text) ?? 0;

                controller.addProduct(product.idProd, qty, pcs);

                // Clear inputs
                selectedProduct.value = null;
                qtyCtrl.clear();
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

  Widget _buildItemsList(BuildContext context) {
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
                  'Daftar Produk',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Obx(() => Text(
                      '${controller.calcItems.length} item',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    )),
              ],
            ),
            const Divider(height: 24),
            Obx(() {
              if (controller.calcItems.isEmpty) {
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
                itemCount: controller.calcItems.length,
                separatorBuilder: (_, __) => const Divider(height: 12),
                itemBuilder: (context, idx) {
                  final item = controller.calcItems[idx];
                  final jumlah = (item['jumlah'] as num? ?? 0).toInt();

                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item['idprod']} - ${item['nama']}',
                              style: textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Qty: ${item['qty']} dus, ${item['pcs']} pcs  •  Harga: ${_currencyFormat.format(item['harga'])}',
                              style:
                                  textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                            ),
                            Text(
                              'Total: Rp ${_currencyFormat.format(jumlah)}  •  Poin: ${item['pointotal']}',
                              style: textTheme.bodySmall?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                        onPressed: () => controller.removeItem(idx),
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

  Widget _buildTotalsCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      color: cs.primaryContainer.withAlpha(50),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 20),
            _buildTotalRow(context, 'Bruto', controller.totalBruto),
            const SizedBox(height: 8),
            _buildTotalRow(context, 'Diskon', controller.discountAmount),
            const SizedBox(height: 8),
            Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Netto',
                        style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      'Rp ${_currencyFormat.format(controller.totalNetto.value)}',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                  ],
                )),
            const SizedBox(height: 8),
            Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Poin', style: textTheme.bodyMedium),
                    Text(
                      '${controller.totalPoin.value}',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.tertiary,
                      ),
                    ),
                  ],
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context, String label, RxInt value) {
    final textTheme = Theme.of(context).textTheme;
    return Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: textTheme.bodyMedium),
            Text(
              'Rp ${_currencyFormat.format(value.value)}',
              style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ));
  }

  Widget _buildActionButtons(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Save Estimate
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            backgroundColor: cs.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => controller.saveEstimate(),
          icon: const Icon(Icons.save_rounded, size: 24),
          label: const Text('Simpan Estimasi'),
        ),
        const SizedBox(height: 12),

        // Convert to Sales Order
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            side: BorderSide(color: cs.tertiary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => _confirmConvert(context),
          icon: Icon(Icons.shopping_cart_checkout_rounded, size: 24, color: cs.tertiary),
          label: Text(
            'Konversi ke Sales Order',
            style: TextStyle(color: cs.tertiary),
          ),
        ),
        const SizedBox(height: 12),

        // New Estimate
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => controller.newEstimate(),
          icon: const Icon(Icons.note_add_outlined),
          label: const Text('Estimasi Baru'),
        ),
      ],
    );
  }

  void _confirmConvert(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Get.defaultDialog(
      title: 'Konversi ke SO',
      middleText:
          'Apakah Anda yakin ingin membuat Sales Order dari estimasi ini?\nEstimasi asli akan tetap tersimpan.',
      textConfirm: 'Ya, Konversi',
      textCancel: 'Batal',
      confirmTextColor: Colors.white,
      buttonColor: cs.primary,
      onConfirm: () {
        Get.back();
        controller.convertToSalesOrder();
      },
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
            if (controller.calcRecap.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded,
                        size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada estimasi hari ini',
                      style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.calcRecap.length,
              itemBuilder: (context, idx) {
                final item = controller.calcRecap[idx];
                final netto = (item['netto'] as num? ?? 0).toInt();

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.calculate_rounded, color: cs.onPrimaryContainer),
                    ),
                    title: Text(
                      item['customer'] as String,
                      style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item['nonota']}  •  Rp ${_currencyFormat.format(netto)}',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    trailing:
                        Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                    onTap: () {
                      // Load this estimate for editing/conversion
                      controller.loadEstimate(item['nonota'] as String);
                      controller.isRecapView.value = false;
                    },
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
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('ID: ${c.idCust} • Daerah: ${c.daerah}'),
                        trailing:
                            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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

  void _showProductSearchSheet(BuildContext context, Rxn<ProdukModel> selectedProduct) {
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
                filteredList.assignAll(controller.produkList.where((p) =>
                    p.nama.toLowerCase().contains(val.toLowerCase()) ||
                    p.idProd.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final p = filteredList[idx];
                      return ListTile(
                        title: Text(p.nama,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            '${p.idProd} • Harga: ${_currencyFormat.format(p.harga)} • Isi: ${p.isipeti}'),
                        trailing:
                            const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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
