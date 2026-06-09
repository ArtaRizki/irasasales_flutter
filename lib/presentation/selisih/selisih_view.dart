import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../data/models/selisih_entry.dart';
import 'selisih_controller.dart';

/// View for the Selisih (Discrepancy) module.
///
/// Displays products with non-zero discrepancy between loaded (iPcsisi)
/// and delivered (iPcsturun) quantities. Provides correction order creation
/// and detail fetching per entry.
///
/// Requirements: 7.2, 7.3
class SelisihView extends GetView<SelisihController> {
  const SelisihView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selisih Barang'),
        centerTitle: true,
        backgroundColor: NativeColors.headerGreen,
        foregroundColor: NativeColors.textOnHeader,
        actions: [
          IconButton(
            onPressed: controller.refreshData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.discrepancies.isEmpty) {
          return _buildErrorState(context);
        }

        if (controller.discrepancies.isEmpty) {
          return _buildEmptyState(context);
        }

        return _buildDiscrepancyList(context);
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ERROR STATE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat data selisih',
              style: NativeFonts.label().copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              style: NativeFonts.summaryText().copyWith(
                color: NativeColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: controller.refreshData,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // EMPTY STATE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: NativeColors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada selisih barang',
              style: NativeFonts.label().copyWith(
                color: NativeColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Semua barang sudah cocok',
              style: NativeFonts.summaryText().copyWith(
                color: NativeColors.hintGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DISCREPANCY LIST (Requirement 7.2)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildDiscrepancyList(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.discrepancies.length,
        itemBuilder: (context, index) {
          final entry = controller.discrepancies[index];
          return _buildDiscrepancyCard(context, entry);
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DISCREPANCY CARD (Requirements 7.2, 7.3)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildDiscrepancyCard(BuildContext context, SelisihEntry entry) {
    final hasCorrection = controller.hasCorrectionOrder(entry);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product header
            Row(
              children: [
                // Selisih indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: entry.iSelisih > 0
                        ? Colors.red.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Selisih: ${entry.iSelisih > 0 ? "+${entry.iSelisih}" : entry.iSelisih}',
                    style: NativeFonts.summaryText().copyWith(
                      fontWeight: FontWeight.bold,
                      color: entry.iSelisih > 0
                          ? Colors.red.shade700
                          : Colors.orange.shade700,
                    ),
                  ),
                ),
                const Spacer(),
                // Correction order badge
                if (hasCorrection)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: NativeColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Koreksi dibuat',
                      style: NativeFonts.summaryText().copyWith(
                        color: NativeColors.primary,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            // Product name / ID
            Text(
              entry.productName.isNotEmpty
                  ? entry.productName
                  : entry.productId,
              style: NativeFonts.label().copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            if (entry.productName.isNotEmpty)
              Text(
                entry.productId,
                style: NativeFonts.summaryText().copyWith(
                  color: NativeColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            const SizedBox(height: 8),
            // Quantity details
            Row(
              children: [
                _buildQtyLabel('Isi', entry.iPcsisi),
                const SizedBox(width: 16),
                _buildQtyLabel('Turun', entry.iPcsturun),
                const SizedBox(width: 16),
                _buildQtyLabel(
                  'Selisih',
                  entry.iSelisih,
                  highlight: true,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Action buttons
            Row(
              children: [
                // Fetch Detail button
                OutlinedButton.icon(
                  onPressed: () => controller.fetchDetail(entry),
                  icon: const Icon(Icons.info_outline, size: 16),
                  label: const Text('Detail'),
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                // Buat Nota Koreksi button (Requirement 7.3)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: hasCorrection
                        ? null
                        : () => controller.createCorrectionOrder(entry),
                    icon: Icon(
                      hasCorrection ? Icons.check : Icons.edit_note,
                      size: 16,
                    ),
                    label: Text(
                      hasCorrection ? 'Koreksi Dibuat' : 'Buat Nota Koreksi',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasCorrection
                          ? NativeColors.backgroundGray
                          : NativeColors.primary,
                      foregroundColor:
                          hasCorrection ? NativeColors.hintGray : Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SHARED WIDGETS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildQtyLabel(String label, int value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: NativeFonts.summaryText().copyWith(
            color: NativeColors.textSecondary,
            fontSize: 11,
          ),
        ),
        Text(
          _formatNumber(value),
          style: NativeFonts.summaryText().copyWith(
            fontWeight: FontWeight.w600,
            color: highlight ? Colors.red.shade700 : NativeColors.textDark,
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    return NumberFormat('#,###', 'id_ID').format(number);
  }
}
