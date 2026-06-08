import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../shared/native_bordered_section.dart';
import '../shared/native_toolbar.dart';
import 'sync_controller.dart';

/// View for the Sync/Transfer Data screen.
///
/// Matches the native `activity_transfer.xml` layout with a toolbar titled
/// "Transfer Data Pusat", date/nopol info row, and bordered sections grouping
/// individual sync action buttons.
///
/// Requirements: 10.1, 10.2, 10.3, 10.4, 10.5
class SyncView extends GetView<SyncController> {
  const SyncView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const NativeToolbar(title: 'Transfer Data Pusat'),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 50dp top margin
                    const SizedBox(height: 50),

                    // Date and Nopol row (Req 10.2)
                    _buildDateNopolRow(),

                    const SizedBox(height: 16),

                    // "Sinkron Data" bordered section (Req 10.3)
                    _buildSinkronDataSection(),

                    // "Perubahan Versi" bordered section (Req 10.4)
                    _buildPerubahanVersiSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Date and vehicle plate number row at top, horizontally centered.
  Widget _buildDateNopolRow() {
    return Obx(() {
      final tanggal = controller.tanggal;
      final nopol = controller.nopol;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Tanggal: $tanggal',
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 14,
              color: NativeColors.textDark,
            ),
          ),
          const SizedBox(width: 20),
          Text(
            'Nopol: $nopol',
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 14,
              color: NativeColors.textDark,
            ),
          ),
        ],
      );
    });
  }

  /// "Sinkron Data" bordered section with vertically stacked sync buttons.
  Widget _buildSinkronDataSection() {
    return NativeBorderedSection(
      label: 'Sinkron Data',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSyncButton('Sync Sales Order', controller.syncSalesOrder),
          _buildSyncButton(
              'Sync Customer Target', controller.syncCustomerTarget),
          _buildSyncButton(
              'Sync Customer Non Target', controller.syncCustomerNonTarget),
          _buildSyncButton('Sync Kendaraan', controller.syncKendaraan),
          _buildSyncButton('Sync Produk', controller.syncProduk),
          _buildSyncButton('Sync Bank', controller.syncBank),
          _buildSyncButton('Sync Kode Kota', controller.syncKodeKota),
          _buildSyncButton('Sync User Login', controller.syncUserLogin),
        ],
      ),
    );
  }

  /// "Perubahan Versi" bordered section with update/execute buttons
  /// and conditional promo sync buttons.
  Widget _buildPerubahanVersiSection() {
    return NativeBorderedSection(
      label: 'Perubahan Versi',
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSyncButton('Update Aplikasi', controller.updateAplikasi),
            _buildSyncButton(
                'Eksekusi Perintah', controller.eksekusiPerintah),
            if (controller.showPromoSync.value) ...[
              _buildSyncButton('Sync Promo', controller.syncPromo),
              _buildSyncButton(
                  'Sync Promo Detail', controller.syncPromoDetail),
            ],
          ],
        );
      }),
    );
  }

  /// A single sync action button matching native styling.
  Widget _buildSyncButton(String label, VoidCallback? onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Obx(() {
        final isRunning = controller.runningSyncStep.value == label;
        return ElevatedButton(
          onPressed: controller.isSyncing.value ? null : onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 44),
            backgroundColor: NativeColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: isRunning
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 14,
                  ),
                ),
        );
      }),
    );
  }
}
