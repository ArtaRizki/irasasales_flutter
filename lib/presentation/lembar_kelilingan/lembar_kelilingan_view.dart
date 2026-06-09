import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../services/lembar_kelilingan_service.dart';
import 'lembar_kelilingan_controller.dart';

/// View for the Lembar Kelilingan (Route Sheet) module.
///
/// Displays route sheet data categorized into three tabs:
/// Terjual (sold), BS Naik (returns picked up), BS Turun (returns dropped).
/// Shows summary totals at the top of each section and highlights
/// unmatched entries with a warning indicator.
///
/// Requirements: 2.2, 2.5, 2.7
class LembarKelilinganView extends GetView<LembarKelilinganController> {
  const LembarKelilinganView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lembar Kelilingan'),
          centerTitle: true,
          backgroundColor: NativeColors.headerGreen,
          foregroundColor: NativeColors.textOnHeader,
          bottom: TabBar(
            onTap: controller.changeTab,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: const [
              Tab(text: 'Terjual'),
              Tab(text: 'BS Naik'),
              Tab(text: 'BS Turun'),
            ],
          ),
        ),
        body: Obx(() {
          final service = Get.find<LembarKelilinganService>();

          if (service.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (service.lastError.value.isNotEmpty &&
              service.entries.isEmpty) {
            return _buildErrorState(context);
          }

          return TabBarView(
            children: [
              _buildCategoryTab(
                context,
                LembarKelilinganService.kategoriTerjual,
              ),
              _buildCategoryTab(
                context,
                LembarKelilinganService.kategoriBsNaik,
              ),
              _buildCategoryTab(
                context,
                LembarKelilinganService.kategoriBsTurun,
              ),
            ],
          );
        }),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ERROR STATE (Requirement 2.6)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildErrorState(BuildContext context) {
    final service = Get.find<LembarKelilinganService>();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat data kelilingan',
              style: NativeFonts.label().copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              service.lastError.value,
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
  // CATEGORY TAB (Requirements 2.2, 2.7)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildCategoryTab(BuildContext context, String kategori) {
    final categorized = controller.categorizedEntries;
    final entries = categorized[kategori] ?? [];
    final totals = controller.summaryTotals;
    final totalQty = totals[kategori] ?? 0;

    if (entries.isEmpty) {
      return _buildEmptyState(context, kategori);
    }

    return RefreshIndicator(
      onRefresh: controller.refreshData,
      child: Column(
        children: [
          // Summary header
          _buildSummaryHeader(context, kategori, totalQty, entries.length),
          // Entry list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return _buildEntryCard(context, entry);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SUMMARY HEADER (Requirement 2.7)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSummaryHeader(
      BuildContext context, String kategori, int totalQty, int itemCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _getCategoryColor(kategori).withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(
            color: _getCategoryColor(kategori).withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getCategoryIcon(kategori),
            size: 20,
            color: _getCategoryColor(kategori),
          ),
          const SizedBox(width: 8),
          Text(
            _getCategoryLabel(kategori),
            style: NativeFonts.label().copyWith(
              fontWeight: FontWeight.w600,
              color: _getCategoryColor(kategori),
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Total Qty: ${_formatNumber(totalQty)}',
                style: NativeFonts.summaryText().copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$itemCount item',
                style: NativeFonts.summaryText().copyWith(
                  color: NativeColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ENTRY CARD (Requirements 2.2, 2.5)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEntryCard(BuildContext context, Map<String, dynamic> entry) {
    final isUnmatched = (entry['matched'] ?? 0) == 0;
    final productId = entry['idprod']?.toString() ?? '-';
    final customerId = entry['id_cust']?.toString() ?? '-';
    final qty = entry['qty'] ?? 0;
    final pcs = entry['pcs'] ?? 0;
    final nonota = entry['nonota']?.toString() ?? '';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Warning indicator for unmatched entries (Requirement 2.5)
            if (isUnmatched)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Tooltip(
                  message: 'Belum cocok dengan nota',
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productId,
                    style: NativeFonts.summaryText().copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Cust: $customerId',
                    style: NativeFonts.summaryText().copyWith(
                      color: NativeColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  if (nonota.isNotEmpty)
                    Text(
                      'Nota: $nonota',
                      style: NativeFonts.summaryText().copyWith(
                        color: NativeColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            // Quantity
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Qty: $qty',
                  style: NativeFonts.summaryText().copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (pcs > 0)
                  Text(
                    'Pcs: $pcs',
                    style: NativeFonts.summaryText().copyWith(
                      color: NativeColors.textSecondary,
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
  // EMPTY STATE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildEmptyState(BuildContext context, String kategori) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getCategoryIcon(kategori),
              size: 64,
              color: NativeColors.hintGray,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada data ${_getCategoryLabel(kategori).toLowerCase()}',
              style: NativeFonts.summaryText().copyWith(
                color: NativeColors.hintGray,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  Color _getCategoryColor(String kategori) {
    switch (kategori) {
      case LembarKelilinganService.kategoriTerjual:
        return NativeColors.primary;
      case LembarKelilinganService.kategoriBsNaik:
        return Colors.orange.shade700;
      case LembarKelilinganService.kategoriBsTurun:
        return Colors.red.shade700;
      default:
        return NativeColors.textSecondary;
    }
  }

  IconData _getCategoryIcon(String kategori) {
    switch (kategori) {
      case LembarKelilinganService.kategoriTerjual:
        return Icons.shopping_cart_outlined;
      case LembarKelilinganService.kategoriBsNaik:
        return Icons.arrow_upward;
      case LembarKelilinganService.kategoriBsTurun:
        return Icons.arrow_downward;
      default:
        return Icons.list;
    }
  }

  String _getCategoryLabel(String kategori) {
    switch (kategori) {
      case LembarKelilinganService.kategoriTerjual:
        return 'Terjual';
      case LembarKelilinganService.kategoriBsNaik:
        return 'BS Naik';
      case LembarKelilinganService.kategoriBsTurun:
        return 'BS Turun';
      default:
        return kategori;
    }
  }

  String _formatNumber(int number) {
    return NumberFormat('#,###', 'id_ID').format(number);
  }
}
