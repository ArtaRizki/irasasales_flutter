import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../shared/native_entry_scaffold.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_table_header.dart';
import 'pkb_controller.dart';

/// View for the PKB (Permohonan Kartu Berlangganan) module using NativeEntryScaffold.
///
/// Displays PKB customer registration entry with native-styled form fields,
/// recap table, and detail view.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 16.2, 16.3
class PkbView extends GetView<PkbController> {
  const PkbView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'PKB',
      scrollable: true,
      headingWidget: _buildHeadingSection(),
      tableWidget: _buildFormFields(context),
      buttonBar: _buildButtonBar(context),
    );
  }

  Widget _buildHeadingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Obx(() => Text(
                      'Sales: ${controller.salesName.value}',
                      style: NativeFonts.summaryText(),
                    )),
              ),
              Obx(() => Text(
                    'Tgl: ${controller.selectedDate.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ],
          ),
          const SizedBox(height: 2),
          Obx(() => Text(
                'Kendaraan: ${controller.noKendaraan.value}',
                style: NativeFonts.summaryText(),
              )),
        ],
      ),
    );
  }

  Widget _buildFormFields(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer Info Section
          Text('Informasi Customer', style: NativeFonts.label()),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Nama Customer *',
            maxLength: 30,
            onChanged: (val) => controller.namaCustomer.value = val,
          ),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Nama Toko *',
            maxLength: 30,
            onChanged: (val) => controller.namaToko.value = val,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: NativeTextField(
                  hint: 'KTP / NIK',
                  onChanged: (val) => controller.ktpNik.value = val,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: NativeTextField(
                  hint: 'NPWP',
                  onChanged: (val) => controller.npwp.value = val,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Address Section
          Text('Alamat', style: NativeFonts.label()),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Alamat Usaha *',
            maxLength: 50,
            onChanged: (val) => controller.alamatUsaha.value = val,
          ),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Alamat Rumah',
            maxLength: 50,
            onChanged: (val) => controller.alamatRumah.value = val,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: NativeTextField(
                  hint: 'RT',
                  onChanged: (val) => controller.rt.value = val,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: NativeTextField(
                  hint: 'RW',
                  onChanged: (val) => controller.rw.value = val,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Kelurahan/Desa',
            onChanged: (val) => controller.kelurahan.value = val,
          ),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Kecamatan',
            onChanged: (val) => controller.kecamatan.value = val,
          ),
          const SizedBox(height: 6),
          NativeTextField(
            hint: 'Kabupaten/Kota',
            onChanged: (val) => controller.kabKota.value = val,
          ),
          const SizedBox(height: 12),

          // Contact Section
          Text('Kontak', style: NativeFonts.label()),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: NativeTextField(
                  hint: 'Telepon 1',
                  keyboardType: TextInputType.phone,
                  onChanged: (val) => controller.telp1.value = val,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: NativeTextField(
                  hint: 'Telepon 2',
                  keyboardType: TextInputType.phone,
                  onChanged: (val) => controller.telp2.value = val,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Payment & Daerah Section
          Text('Pembayaran & Daerah', style: NativeFonts.label()),
          const SizedBox(height: 6),
          // Cara Bayar
          Obx(() {
            final items = controller.caraBayarOptions
                .map((e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e),
                    ))
                .toList();
            return NativeSpinner<String>(
              items: items,
              value: controller.caraBayar.value.isEmpty
                  ? null
                  : controller.caraBayar.value,
              hint: 'Cara Bayar *',
              onChanged: (val) => controller.caraBayar.value = val ?? '',
            );
          }),
          const SizedBox(height: 6),
          // Daerah
          Obx(() {
            final items = controller.daerahList
                .map((d) => DropdownMenuItem<String>(
                      value: d.daerah,
                      child: Text(d.daerah),
                    ))
                .toList();
            return NativeSpinner<String>(
              items: items,
              value: controller.selectedDaerah.value.isEmpty
                  ? null
                  : controller.selectedDaerah.value,
              hint: 'Daerah *',
              onChanged: (val) => controller.selectedDaerah.value = val ?? '',
            );
          }),
          const SizedBox(height: 6),
          // GPS
          Obx(() => Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.koordinat.value.isNotEmpty
                          ? 'GPS: ${controller.koordinat.value}'
                          : 'GPS: Belum diambil',
                      style: NativeFonts.summaryText(),
                    ),
                  ),
                  SizedBox(
                    height: 30,
                    child: ElevatedButton(
                      onPressed: () => controller.captureGps(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NativeColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child:
                          const Text('Ambil GPS', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BUTTON BAR
  // ═══════════════════════════════════════════════════════════════

  Widget _buildButtonBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () => controller.savePkb(),
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => controller.toggleView(),
            style: ElevatedButton.styleFrom(
              backgroundColor: NativeColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Rekap'),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP VIEW
  // ═══════════════════════════════════════════════════════════════

  Widget _buildRecapView(BuildContext context) {
    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Rekap PKB',
      scrollable: false,
      headingWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Obx(() => Text(
                    'Sales: ${controller.salesName.value}',
                    style: NativeFonts.summaryText(),
                  )),
            ),
            Obx(() => Text(
                  'Tgl: ${controller.selectedDate.value}',
                  style: NativeFonts.summaryText(),
                )),
          ],
        ),
      ),
      tableWidget: Expanded(child: _buildRecapTable()),
      buttonBar: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => controller.toggleView(),
              style: ElevatedButton.styleFrom(
                backgroundColor: NativeColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Entry Baru'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecapTable() {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: NativeTableHeader(
            columns: const [
              TableColumnDef(title: 'No', width: 35),
              TableColumnDef(title: 'No PKB', width: 120),
              TableColumnDef(title: 'Nama', width: 120),
              TableColumnDef(title: 'Toko', width: 100),
              TableColumnDef(title: 'Daerah', width: 80),
              TableColumnDef(title: 'Sync', width: 50),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.pkbRecap.isEmpty) {
              return Center(
                child: Text(
                  'Belum ada data PKB',
                  style: NativeFonts.summaryText(),
                ),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 505, // sum of column widths
                child: _PkbRecapList(
                  items: controller.pkbRecap,
                  onTap: (item) => controller.showDetail(item),
                ),
              ),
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
    final pkb = controller.selectedPkbDetail.value;
    if (pkb == null) {
      return const Center(child: Text('Data tidak tersedia.'));
    }

    return NativeEntryScaffold(
      title: 'PENJUALAN',
      subtitle: 'Detail PKB',
      scrollable: true,
      headingWidget: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sync status
            Row(
              children: [
                Icon(
                  pkb.statsync == '1' ? Icons.cloud_done : Icons.cloud_off,
                  size: 16,
                  color: pkb.statsync == '1' ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  pkb.statsync == '1' ? 'Synced' : 'Belum Sync',
                  style: NativeFonts.summaryText(),
                ),
              ],
            ),
            const Divider(),
            _detailSection('Informasi Utama', [
              _detailRow('No PKB', pkb.nopkb),
              _detailRow('Tanggal', pkb.tanggal),
              _detailRow('ID Customer', pkb.idcust),
              _detailRow('Nama Customer', pkb.nama),
              _detailRow('Nama Toko', pkb.namatoko),
            ]),
            const SizedBox(height: 8),
            _detailSection('Identitas', [
              _detailRow('KTP/NIK', pkb.ktp),
              _detailRow('NPWP', pkb.npwp),
            ]),
            const SizedBox(height: 8),
            _detailSection('Alamat', [
              _detailRow('Alamat Usaha', pkb.alamatusaha),
              _detailRow('Alamat Rumah', pkb.alamatrumah),
              _detailRow('RT/RW', '${pkb.rtrumah}/${pkb.rwrumah}'),
              _detailRow('Kelurahan', pkb.desarumah),
              _detailRow('Kecamatan', pkb.camatrumah),
              _detailRow('Kab/Kota', pkb.kabkodyarumah),
              _detailRow('Daerah', pkb.daerah),
            ]),
            const SizedBox(height: 8),
            _detailSection('Kontak & Pembayaran', [
              _detailRow('Telepon 1', pkb.telp1),
              _detailRow('Telepon 2', pkb.telp2),
              _detailRow('Cara Bayar', pkb.carabayar),
            ]),
            const SizedBox(height: 8),
            _detailSection('GPS & Sales', [
              _detailRow('Koordinat',
                  pkb.koordinat.isNotEmpty ? pkb.koordinat : '-'),
              _detailRow('Sales', pkb.salespkb),
              _detailRow('Status Customer', pkb.statcust),
            ]),
          ],
        ),
      ),
      buttonBar: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => controller.closeDetail(),
              style: ElevatedButton.styleFrom(
                backgroundColor: NativeColors.backgroundGray,
                foregroundColor: NativeColors.textDark,
              ),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailSection(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: NativeFonts.label().copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        ...rows,
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: NativeFonts.summaryText()),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '-',
              style:
                  NativeFonts.summaryText().copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stateful list with single-choice selection (bg_key highlight) for PKB recap.
class _PkbRecapList extends StatefulWidget {
  final List items;
  final void Function(dynamic item) onTap;

  const _PkbRecapList({required this.items, required this.onTap});

  @override
  State<_PkbRecapList> createState() => _PkbRecapListState();
}

class _PkbRecapListState extends State<_PkbRecapList> {
  int? _selectedIndex;

  /// bg_key selection highlight color matching native selector.
  static const Color _selectionHighlight = Color(0xFFE8F5E9);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.items.length,
      itemBuilder: (context, index) {
        final item = widget.items[index];
        final isSelected = _selectedIndex == index;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedIndex = isSelected ? null : index;
            });
          },
          onDoubleTap: () => widget.onTap(item),
          child: Container(
            color: isSelected
                ? _selectionHighlight
                : (index.isEven ? Colors.white : const Color(0xFFF5F5F5)),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 35,
                  child: Text(
                    '${index + 1}',
                    textAlign: TextAlign.center,
                    style: NativeFonts.summaryText(),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    item.nopkb,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    item.nama,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    item.namatoko,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    item.daerah,
                    style: NativeFonts.summaryText(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Icon(
                    item.statsync == '1' ? Icons.cloud_done : Icons.cloud_off,
                    size: 16,
                    color: item.statsync == '1' ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
