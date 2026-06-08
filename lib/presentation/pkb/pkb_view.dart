import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'pkb_controller.dart';

class PkbView extends GetView<PkbController> {
  const PkbView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PKB - Registrasi Customer'),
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
        if (controller.isDetailView.value) {
          return _buildDetailView(context);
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
                _buildCustomerInfoCard(context),
                const SizedBox(height: 16),
                _buildAddressCard(context),
                const SizedBox(height: 16),
                _buildContactCard(context),
                const SizedBox(height: 16),
                _buildPaymentDaerahCard(context),
                const SizedBox(height: 16),
                _buildSaveButton(context),
                const SizedBox(height: 24),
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
                'PKB',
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

  Widget _buildCustomerInfoCard(BuildContext context) {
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
            TextFormField(
              maxLength: 30,
              decoration: const InputDecoration(
                labelText: 'Nama Customer *',
                prefixIcon: Icon(Icons.person_rounded),
                counterText: '',
              ),
              onChanged: (val) => controller.namaCustomer.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              maxLength: 30,
              decoration: const InputDecoration(
                labelText: 'Nama Toko *',
                prefixIcon: Icon(Icons.store_rounded),
                counterText: '',
              ),
              onChanged: (val) => controller.namaToko.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'KTP / NIK',
                prefixIcon: Icon(Icons.badge_rounded),
              ),
              onChanged: (val) => controller.ktpNik.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'NPWP',
                prefixIcon: Icon(Icons.account_balance_rounded),
              ),
              onChanged: (val) => controller.npwp.value = val,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alamat',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextFormField(
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Alamat Usaha *',
                prefixIcon: Icon(Icons.business_rounded),
                counterText: '',
              ),
              onChanged: (val) => controller.alamatUsaha.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'Alamat Rumah',
                prefixIcon: Icon(Icons.home_rounded),
                counterText: '',
              ),
              onChanged: (val) => controller.alamatRumah.value = val,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'RT',
                      prefixIcon: Icon(Icons.location_on_rounded),
                    ),
                    onChanged: (val) => controller.rt.value = val,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'RW',
                      prefixIcon: Icon(Icons.location_on_rounded),
                    ),
                    onChanged: (val) => controller.rw.value = val,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Kelurahan/Desa',
                prefixIcon: Icon(Icons.map_rounded),
              ),
              onChanged: (val) => controller.kelurahan.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Kecamatan',
                prefixIcon: Icon(Icons.map_rounded),
              ),
              onChanged: (val) => controller.kecamatan.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Kabupaten/Kota',
                prefixIcon: Icon(Icons.location_city_rounded),
              ),
              onChanged: (val) => controller.kabKota.value = val,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kontak',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextFormField(
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telepon 1',
                prefixIcon: Icon(Icons.phone_rounded),
                hintText: 'Hanya angka, tanpa simbol',
              ),
              onChanged: (val) => controller.telp1.value = val,
            ),
            const SizedBox(height: 12),
            TextFormField(
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telepon 2',
                prefixIcon: Icon(Icons.phone_rounded),
                hintText: 'Hanya angka, tanpa simbol',
              ),
              onChanged: (val) => controller.telp2.value = val,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDaerahCard(BuildContext context) {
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
              'Pembayaran & Daerah',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            // Cara Bayar dropdown
            Obx(() => DropdownButtonFormField<String>(
                  value: controller.caraBayar.value.isEmpty
                      ? null
                      : controller.caraBayar.value,
                  decoration: const InputDecoration(
                    labelText: 'Cara Bayar *',
                    prefixIcon: Icon(Icons.payment_rounded),
                  ),
                  items: controller.caraBayarOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    controller.caraBayar.value = val ?? '';
                  },
                )),
            const SizedBox(height: 12),
            // Daerah dropdown
            Obx(() => DropdownButtonFormField<String>(
                  value: controller.selectedDaerah.value.isEmpty
                      ? null
                      : controller.selectedDaerah.value,
                  decoration: const InputDecoration(
                    labelText: 'Daerah *',
                    prefixIcon: Icon(Icons.terrain_rounded),
                  ),
                  items: controller.daerahList
                      .map((d) => DropdownMenuItem(
                            value: d.daerah,
                            child: Text(d.daerah),
                          ))
                      .toList(),
                  onChanged: (val) {
                    controller.selectedDaerah.value = val ?? '';
                  },
                )),
            const SizedBox(height: 12),
            // GPS coordinates display
            Obx(() => Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.koordinat.value.isNotEmpty
                            ? 'GPS: ${controller.koordinat.value}'
                            : 'GPS: Belum diambil',
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => controller.captureGps(),
                      icon: const Icon(Icons.gps_fixed_rounded, size: 18),
                      label: const Text('Ambil GPS'),
                    ),
                  ],
                )),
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
      onPressed: () => controller.savePkb(),
      icon: const Icon(Icons.save_rounded, size: 24),
      label: const Text('Simpan PKB'),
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
            if (controller.pkbRecap.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded, size: 64, color: cs.onSurfaceVariant.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada data PKB',
                      style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.pkbRecap.length,
              itemBuilder: (context, idx) {
                final item = controller.pkbRecap[idx];
                final syncIcon = item.statsync == '1'
                    ? Icon(Icons.cloud_done_rounded, color: Colors.green[600], size: 20)
                    : Icon(Icons.cloud_off_rounded, color: cs.error, size: 20);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Icon(Icons.person_add_rounded, color: cs.onPrimaryContainer),
                    ),
                    title: Text(
                      item.nama,
                      style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Toko: ${item.namatoko} • No: ${item.nopkb}\nDaerah: ${item.daerah} • ${item.tanggal}',
                      style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    trailing: syncIcon,
                    isThreeLine: true,
                    onTap: () => controller.showDetail(item),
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
  // DETAIL VIEW (Full-screen)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildDetailView(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pkb = controller.selectedPkbDetail.value;

    if (pkb == null) {
      return const Center(child: Text('Data tidak tersedia.'));
    }

    return Column(
      children: [
        // Back button header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: cs.outlineVariant.withAlpha(50))),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => controller.closeDetail(),
              ),
              Text(
                'Detail PKB',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              pkb.statsync == '1'
                  ? Chip(
                      label: const Text('Synced'),
                      avatar: Icon(Icons.cloud_done_rounded, color: Colors.green[600], size: 16),
                    )
                  : Chip(
                      label: const Text('Belum Sync'),
                      avatar: Icon(Icons.cloud_off_rounded, color: cs.error, size: 16),
                    ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection('Informasi Utama', [
                  _detailRow('No PKB', pkb.nopkb),
                  _detailRow('Tanggal', pkb.tanggal),
                  _detailRow('ID Customer', pkb.idcust),
                  _detailRow('Nama Customer', pkb.nama),
                  _detailRow('Nama Toko', pkb.namatoko),
                ]),
                const SizedBox(height: 16),
                _detailSection('Identitas', [
                  _detailRow('KTP/NIK', pkb.ktp),
                  _detailRow('NPWP', pkb.npwp),
                ]),
                const SizedBox(height: 16),
                _detailSection('Alamat', [
                  _detailRow('Alamat Usaha', pkb.alamatusaha),
                  _detailRow('Alamat Rumah', pkb.alamatrumah),
                  _detailRow('RT/RW', '${pkb.rtrumah}/${pkb.rwrumah}'),
                  _detailRow('Kelurahan', pkb.desarumah),
                  _detailRow('Kecamatan', pkb.camatrumah),
                  _detailRow('Kab/Kota', pkb.kabkodyarumah),
                  _detailRow('Daerah', pkb.daerah),
                ]),
                const SizedBox(height: 16),
                _detailSection('Kontak & Pembayaran', [
                  _detailRow('Telepon 1', pkb.telp1),
                  _detailRow('Telepon 2', pkb.telp2),
                  _detailRow('Cara Bayar', pkb.carabayar),
                ]),
                const SizedBox(height: 16),
                _detailSection('GPS & Sales', [
                  _detailRow('Koordinat', pkb.koordinat.isNotEmpty ? pkb.koordinat : '-'),
                  _detailRow('Sales', pkb.salespkb),
                  _detailRow('Status Customer', pkb.statcust),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailSection(String title, List<Widget> rows) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const Divider(height: 16),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '-',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
