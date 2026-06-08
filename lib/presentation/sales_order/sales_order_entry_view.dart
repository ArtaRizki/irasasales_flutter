import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'sales_order_entry_controller.dart';
import '../../data/models/models.dart';

class SalesOrderEntryView extends GetView<SalesOrderEntryController> {
  const SalesOrderEntryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.isEditMode.value ? 'Edit Sales Order' : 'Sales Order Baru')),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Header Metadata ───────────────────────────────────────
          _buildGlassmorphicHeader(context),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Region & Customer Selection ──────────────────────────
                  _buildCustomerSelectorCard(context),
                  const SizedBox(height: 16),

                  // ── Product Input Form (Only visible after Customer is selected) ──
                  Obx(() {
                    if (controller.selectedCustomer.value == null) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProductInputCard(context),
                        const SizedBox(height: 16),
                        _buildCartListCard(context),
                        const SizedBox(height: 16),
                        _buildCheckoutSummaryCard(context),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // WIDGET BUILDERS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildGlassmorphicHeader(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: cs.outlineVariant.withAlpha(50))),
      ),
      child: Column(
        children: [
          Row(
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
                        'No. Kendaraan: ${controller.noKendaraan.value}',
                        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      )),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Obx(() => Text(
                        'Nota: ${controller.nonota.value}',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.primary,
                        ),
                      )),
                  Obx(() => Text(
                        'Tanggal: ${controller.selectedDate.value}',
                        style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      )),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSelectorCard(BuildContext context) {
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
              'Informasi Customer',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Daerah Dropdown
            Obx(() => DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Pilih Daerah',
                    prefixIcon: Icon(Icons.map_rounded),
                  ),
                  value: controller.selectedDaerah.value.isEmpty
                      ? null
                      : controller.selectedDaerah.value,
                  items: controller.daerahList.map((d) {
                    return DropdownMenuItem<String>(
                      value: d.daerah,
                      child: Text(d.daerah),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      controller.onDaerahChanged(val);
                    }
                  },
                )),
            const SizedBox(height: 12),

            // Customer Selector Button
            Obx(() {
              final enabled = controller.selectedDaerah.value.isNotEmpty;
              final selectedCust = controller.selectedCustomer.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: enabled ? cs.primary : cs.outlineVariant),
                ),
                onPressed: enabled ? () => _showCustomerSearchSheet(context) : null,
                icon: const Icon(Icons.person_search_rounded),
                label: Text(
                  selectedCust != null ? selectedCust.nama : 'Pilih Customer...',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: selectedCust != null ? FontWeight.w700 : FontWeight.normal,
                    color: enabled ? cs.onSurface : cs.onSurfaceVariant.withAlpha(100),
                  ),
                ),
              );
            }),

            // Display selected customer telp
            Obx(() {
              final cust = controller.selectedCustomer.value;
              if (cust == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.phone_iphone_rounded, size: 16, color: cs.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Telp 1: ${cust.telp1.isEmpty ? "-" : cust.telp1}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone_rounded, size: 16, color: cs.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Telp 2: ${cust.telp2.isEmpty ? "-" : cust.telp2}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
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

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Input Produk & Kuantitas',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // Product selection trigger button
            Obx(() {
              final selectedProd = controller.selectedProduct.value;
              return OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: cs.primary),
                ),
                onPressed: () => _showProductSearchSheet(context),
                icon: const Icon(Icons.shopping_bag_rounded),
                label: Text(
                  selectedProd != null ? selectedProd.nama : 'Pilih Produk...',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: selectedProd != null ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
              );
            }),

            Obx(() {
              final prod = controller.selectedProduct.value;
              if (prod == null) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Display product details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Isi per Peti: ${prod.isipeti} pcs', style: textTheme.bodySmall),
                      Text('Kategori: ${prod.kategori}', style: textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Qty & Pcs entry row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Qty (Peti/Dus)',
                            prefixIcon: Icon(Icons.inventory_2_rounded),
                          ),
                          onChanged: (val) {
                            controller.qtyInput.value = int.tryParse(val) ?? 0;
                            controller.updateLivePricing();
                          },
                          initialValue: controller.qtyInput.value == 0 ? '' : controller.qtyInput.value.toString(),
                          key: ValueKey('qty_${prod.idProd}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Pcs (Eceran)',
                            prefixIcon: Icon(Icons.widgets_rounded),
                          ),
                          onChanged: (val) {
                            controller.pcsInput.value = int.tryParse(val) ?? 0;
                            controller.updateLivePricing();
                          },
                          initialValue: controller.pcsInput.value == 0 ? '' : controller.pcsInput.value.toString(),
                          key: ValueKey('pcs_${prod.idProd}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Pricing checkboxes (Hargalama, PoinPromo)
                  Row(
                    children: [
                      Expanded(
                        child: Obx(() => CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('Harga Lama', style: textTheme.bodyMedium),
                              value: controller.isHargaLama.value,
                              onChanged: (val) {
                                controller.isHargaLama.value = val ?? false;
                                controller.updateLivePricing();
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            )),
                      ),
                      Expanded(
                        child: Obx(() => CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('Poin Promo', style: textTheme.bodyMedium),
                              value: controller.isPoinPromo.value,
                              onChanged: (val) {
                                controller.isPoinPromo.value = val ?? false;
                                controller.updateLivePricing();
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            )),
                      ),
                    ],
                  ),

                  // BS (Barang Rusak) Checked toggle
                  Obx(() => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('Barang Rusak (BS / Retur)', style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        value: controller.isBs.value,
                        onChanged: (val) {
                          controller.isBs.value = val;
                        },
                      )),

                  // BS Input Fields
                  Obx(() {
                    if (!controller.isBs.value) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.errorContainer.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.error.withAlpha(50)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: 'BS Qty'),
                                  onChanged: (val) => controller.bsQtyInput.value = int.tryParse(val) ?? 0,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: 'BS Pcs'),
                                  onChanged: (val) => controller.bsPcsInput.value = int.tryParse(val) ?? 0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'Penyebab BS'),
                            items: controller.bsSebabOptions.map((opt) {
                              return DropdownMenuItem(value: opt, child: Text(opt));
                            }).toList(),
                            onChanged: (val) => controller.bsSebab.value = val ?? '',
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            decoration: const InputDecoration(labelText: 'Catatan BS'),
                            onChanged: (val) => controller.bsSebabKet.value = val,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  decoration: const InputDecoration(labelText: 'Kode Prod'),
                                  onChanged: (val) => controller.bsKodeprod.value = val,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  decoration: const InputDecoration(labelText: 'Exp Date (DD/MM/YY)'),
                                  onChanged: (val) => controller.bsExpdate.value = val,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),

                  const Divider(height: 24),

                  // Live pricing summary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Estimasi Harga', style: textTheme.bodySmall),
                          Obx(() => Text(
                                NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                                    .format(controller.currentJumlah.value),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary,
                                ),
                              )),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Poin Diperoleh', style: textTheme.bodySmall),
                          Obx(() => Text(
                                '${controller.currentJumlahPoin.value} Poin',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: cs.tertiary,
                                ),
                              )),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: cs.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => controller.addToCart(),
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: const Text('Tambah ke Keranjang'),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCartListCard(BuildContext context) {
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
              'Keranjang Belanja',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 24),

            Obx(() {
              if (controller.cartItems.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Keranjang kosong',
                      style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.cartItems.length,
                separatorBuilder: (_, __) => const Divider(height: 16),
                itemBuilder: (context, idx) {
                  final item = controller.cartItems[idx];
                  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['nama_produk'] ?? '',
                              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Qty: ${item['qty']} Peti • Pcs: ${item['pcs']} (${item['jumlah']} pcs total)',
                              style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                            ),
                            Text(
                              'Harga: ${currencyFormat.format(item['harga'])} • Poin: ${item['pointotal']}',
                              style: textTheme.bodySmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                            ),
                            if (item['bssebab'] != null && item['bssebab'].toString().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Retur BS: ${item['bsqty']} Peti • ${item['bspcs']} Pcs (${item['bssebab']})',
                                  style: textTheme.bodySmall?.copyWith(color: cs.error, fontWeight: FontWeight.w600),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            currencyFormat.format(item['jumlah'] ?? 0),
                            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                            onPressed: () => controller.deleteCartItem(item['produk']),
                          ),
                        ],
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

  Widget _buildCheckoutSummaryCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final noteController = TextEditingController();
    var selectedPayment = '0'.obs;

    final rpFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan Checkout',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 24),

            _buildSummaryRow('Total Bruto', Obx(() => Text(rpFormat.format(controller.totalBruto.value), style: textTheme.bodyLarge))),
            const SizedBox(height: 8),
            _buildSummaryRow('Total Poin', Obx(() => Text('${controller.totalPoin.value} Poin', style: textTheme.bodyLarge))),
            const SizedBox(height: 8),
            _buildSummaryRow('Diskon Poin (%)', Obx(() => Text('${controller.discountPercentage.value}%', style: textTheme.bodyLarge))),
            const SizedBox(height: 8),
            _buildSummaryRow('Potongan Diskon', Obx(() => Text(rpFormat.format(controller.discountAmount.value), style: textTheme.bodyLarge?.copyWith(color: cs.error)))),
            const Divider(height: 24),
            _buildSummaryRow('Total Netto', Obx(() => Text(rpFormat.format(controller.totalNetto.value), style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: cs.primary)))),
            
            const SizedBox(height: 16),

            // Cara Bayar
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Cara Pembayaran', prefixIcon: Icon(Icons.payment_rounded)),
              initialValue: '0',
              items: const [
                DropdownMenuItem(value: '0', child: Text('Tunai (Cash)')),
                DropdownMenuItem(value: '1', child: Text('Transfer Bank')),
                DropdownMenuItem(value: '2', child: Text('EDC / Debit')),
                DropdownMenuItem(value: '3', child: Text('QRIS')),
              ],
              onChanged: (val) {
                if (val != null) selectedPayment.value = val;
              },
            ),
            const SizedBox(height: 12),

            // Keterangan
            TextFormField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Catatan / Keterangan Order',
                prefixIcon: Icon(Icons.note_alt_rounded),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: cs.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => controller.saveSalesOrder(selectedPayment.value, noteController.text),
              icon: const Icon(Icons.check_circle_rounded, size: 24),
              label: const Text('Simpan Sales Order'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, Widget valWidget) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        valWidget,
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SEARCH DIALOG SHEETS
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
                        subtitle: Text('ID: ${c.idCust} • Tipe Harga: ${c.jenisHarga}'),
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

  void _showProductSearchSheet(BuildContext context) {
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
                    .where((p) => p.nama.toLowerCase().contains(val.toLowerCase()) || p.idProd.toLowerCase().contains(val.toLowerCase())));
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() => ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, idx) {
                      final p = filteredList[idx];
                      final rpFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
                      return ListTile(
                        title: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${p.idProd} • ${p.kategori} • ${rpFormat.format(p.harga)}'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () {
                          controller.onProductChanged(p);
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
