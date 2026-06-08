import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../shared/native_bordered_section.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_toolbar.dart';
import 'settings_controller.dart';

/// View for the Settings module.
///
/// Displays the native-style settings screen with NativeToolbar titled
/// "Setting Program", toggle switches in paired rows inside bordered sections,
/// phone number config, biaya config, and kelilingan config.
///
/// Requirements: 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 14.1, 14.2
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── NativeToolbar ─────────────────────────────────────
              const NativeToolbar(title: 'Setting Program'),
              const SizedBox(height: 50),

              // ── Konfigurasi Umum ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildKonfigurasiUmum(),
              ),

              // ── Konfigurasi No HP ────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildKonfigurasiNoHp(),
              ),

              // ── Konfigurasi Buka Simpan Permanen Biaya ───────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildKonfigurasibiaya(),
              ),

              // ── Konfigurasi Kelilingan ───────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildKonfigurasiKelilingan(),
              ),

              // ── Konfigurasi Koneksi Server ───────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildKonfigurasiKoneksi(),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // KONFIGURASI UMUM - Switch toggles in paired rows
  // ═══════════════════════════════════════════════════════════════

  Widget _buildKonfigurasiUmum() {
    return NativeBorderedSection(
      label: 'Konfigurasi Umum',
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Konfigurasi Umum',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'Roboto',
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildSwitchRow(
            'Tanggal Test',
            controller.swTanggalTest,
            'sw_test',
            'Cetak SO',
            controller.swCetakSo,
            'sw_printSo',
          ),
          _buildSwitchRow(
            'Lokasi Listener',
            controller.swLokasiListener,
            'sw_lokasi',
            'Cetak Nota',
            controller.swCetakNota,
            'sw_printNota',
          ),
          _buildSwitchRow(
            'Tampil Tagihan',
            controller.swTampilTagihan,
            'sw_tampilTagihan',
            'Cetak Setoran',
            controller.swCetakSetoran,
            'sw_printSetor',
          ),
          _buildSwitchRow(
            'Tampil Nota',
            controller.swTampilNota,
            'sw_tampilNota',
            'Cetak Nota\nharus Bayar',
            controller.swCetakNotaHarusBayar,
            'sw_printNotaHarusBayar',
          ),
          _buildSwitchRow(
            'Tampil SO',
            controller.swTampilSo,
            'sw_tampilSo',
            'Cetak PKB',
            controller.swCetakPkb,
            'sw_printPkb',
          ),
          _buildSwitchRow(
            'API Dev',
            controller.swApiDev,
            'sw_apiDev',
            'Tes Barang\nTurun',
            controller.swTesBarangTurun,
            'sw_tesBarangturun',
          ),
          _buildSwitchRow(
            'Lock Barang',
            controller.swLockBarang,
            'sw_tesLockbarang',
            'Histori Poin',
            controller.swHistoriPoin,
            'sw_historiPoin',
          ),
          _buildSwitchRow(
            'Tampil\nMinta Muat',
            controller.swTampilMintaMuat,
            'sw_tampilMintamuat',
            'Cetak\nTagihan',
            controller.swCetakTagihan,
            'sw_printTagihSelisih',
          ),
          _buildSwitchRow(
            'Main Server',
            controller.swMainServer,
            'sw_mainServerSetting',
            'Cetak\nKompetitor',
            controller.swCetakKompetitor,
            'sw_printKompetitor',
          ),
          _buildSwitchRow(
            'Sampel Mkt',
            controller.swSampelMkt,
            'sw_sampelMkt',
            'Cetak\nDenominasi',
            controller.swCetakDenominasi,
            'sw_printDenominasi',
          ),
          // PKB NT alone on its row
          _buildSingleSwitchRow(
            'PKB NT',
            controller.swPkbNt,
            'sw_pkbNt',
          ),
        ],
      ),
    );
  }

  /// Builds a row with two label-switch pairs arranged horizontally.
  Widget _buildSwitchRow(
    String label1,
    RxBool value1,
    String key1,
    String label2,
    RxBool value2,
    String key2,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Row(
        children: [
          // First pair
          Expanded(
            child: Obx(() => Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$label1 :',
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                    Switch(
                      value: value1.value,
                      onChanged: (_) =>
                          controller.toggleSwitch(key1, value1),
                      activeTrackColor: const Color(0xFF008577),
                      thumbColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.white;
                        }
                        return null;
                      }),
                    ),
                  ],
                )),
          ),
          // Second pair
          Expanded(
            child: Obx(() => Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$label2 :',
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                    Switch(
                      value: value2.value,
                      onChanged: (_) =>
                          controller.toggleSwitch(key2, value2),
                      activeTrackColor: const Color(0xFF008577),
                      thumbColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.white;
                        }
                        return null;
                      }),
                    ),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  /// Builds a row with a single label-switch pair (for odd entries like PKB NT).
  Widget _buildSingleSwitchRow(
    String label,
    RxBool value,
    String key,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$label :',
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                    Switch(
                      value: value.value,
                      onChanged: (_) =>
                          controller.toggleSwitch(key, value),
                      activeTrackColor: const Color(0xFF008577),
                      thumbColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.white;
                        }
                        return null;
                      }),
                    ),
                  ],
                )),
          ),
          const Expanded(child: SizedBox()),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // KONFIGURASI NO HP
  // ═══════════════════════════════════════════════════════════════

  Widget _buildKonfigurasiNoHp() {
    return NativeBorderedSection(
      label: 'Konfigurasi No HP',
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 4),
          const Text(
            'Konfigurasi No HP',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'No HP :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NativeTextField(
                width: 230,
                hint: '',
                maxLength: 12,
                keyboardType: TextInputType.number,
                controller: TextEditingController(text: controller.noHp.value),
                onChanged: (val) => controller.noHp.value = val,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: NativeButton(
              text: 'Simpan No HP',
              width: 200,
              height: 50,
              onPressed: controller.saveNoHp,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // KONFIGURASI BUKA SIMPAN PERMANEN BIAYA
  // ═══════════════════════════════════════════════════════════════

  Widget _buildKonfigurasibiaya() {
    return NativeBorderedSection(
      label: 'Konfigurasi Buka Simpan Permanen Biaya',
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 4),
          const Text(
            'Konfigurasi Buka Simpan Permanen Biaya',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'Tanggal :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NativeTextField(
                width: 230,
                hint: '',
                maxLength: 12,
                keyboardType: TextInputType.number,
                controller:
                    TextEditingController(text: controller.tanggalBiaya.value),
                onChanged: (val) => controller.tanggalBiaya.value = val,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: NativeButton(
              text: 'Buka Kunci Biaya',
              width: 200,
              height: 50,
              onPressed: controller.bukaKunciBiaya,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // KONFIGURASI KELILINGAN
  // ═══════════════════════════════════════════════════════════════

  Widget _buildKonfigurasiKelilingan() {
    return NativeBorderedSection(
      label: 'Konfigurasi Kelilingan',
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 4),
          const Text(
            'Konfigurasi Kelilingan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'Kelilingan :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NativeTextField(
                width: 230,
                hint: '',
                maxLength: 4,
                controller:
                    TextEditingController(text: controller.kelilingan.value),
                onChanged: (val) => controller.kelilingan.value = val,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'Cabang :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 25),
              Expanded(
                child: NativeTextField(
                  hint: '',
                  controller:
                      TextEditingController(text: controller.cabang.value),
                  onChanged: (val) => controller.cabang.value = val,
                ),
              ),
              const SizedBox(width: 15),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // KONFIGURASI KONEKSI SERVER
  // ═══════════════════════════════════════════════════════════════

  Widget _buildKonfigurasiKoneksi() {
    return NativeBorderedSection(
      label: 'Konfigurasi Koneksi Server',
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 4),
          const Text(
            'Konfigurasi Koneksi Server',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'IP Address :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NativeTextField(
                width: 230,
                hint: 'contoh: 192.168.1.1',
                controller: TextEditingController(
                    text: controller.serverAddress.value),
                onChanged: (val) => controller.serverAddress.value = val,
              ),
            ],
          ),
          Obx(() => controller.addressError.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(left: 15, top: 4),
                  child: Text(
                    controller.addressError.value,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontFamily: 'Roboto',
                    ),
                  ),
                )
              : const SizedBox.shrink()),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'Port :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NativeTextField(
                width: 230,
                hint: 'contoh: 10103',
                maxLength: 5,
                keyboardType: TextInputType.number,
                controller:
                    TextEditingController(text: controller.serverPort.value),
                onChanged: (val) => controller.serverPort.value = val,
              ),
            ],
          ),
          Obx(() => controller.portError.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(left: 15, top: 4),
                  child: Text(
                    controller.portError.value,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontFamily: 'Roboto',
                    ),
                  ),
                )
              : const SizedBox.shrink()),
          const SizedBox(height: 10),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 15),
                child: Text(
                  'No HP :',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NativeTextField(
                width: 230,
                hint: '',
                maxLength: 12,
                keyboardType: TextInputType.number,
                controller:
                    TextEditingController(text: controller.deviceId.value),
                onChanged: (val) => controller.deviceId.value = val,
              ),
            ],
          ),
          Obx(() => controller.errorMessage.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(left: 15, top: 8),
                  child: Text(
                    controller.errorMessage.value,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontFamily: 'Roboto',
                    ),
                  ),
                )
              : const SizedBox.shrink()),
          const SizedBox(height: 16),
          Center(
            child: Obx(() => NativeButton(
                  text: controller.isSaving.value
                      ? 'Menyimpan...'
                      : 'Simpan Koneksi',
                  width: 200,
                  height: 50,
                  onPressed: controller.isSaving.value
                      ? null
                      : controller.saveAndNavigateToLogin,
                )),
          ),
        ],
      ),
    );
  }
}
