import 'package:get/get.dart';

import '../../data/models/selisih_entry.dart';
import '../../services/selisih_manager.dart';

/// Controller for the Selisih (Discrepancy) view.
///
/// Wraps the SelisihManager and exposes reactive state for the view.
/// Handles correction order creation and detail fetching.
///
/// Requirements: 7.2, 7.3
class SelisihController extends GetxController {
  late final SelisihManager _manager;

  // ── Observable state ─────────────────────────────────────────────────────
  final discrepancies = <SelisihEntry>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  /// Tracks which items have correction orders (productId → bool).
  final correctionStatus = <String, bool>{}.obs;

  // Parameters passed via Get.arguments
  String get tanggal => Get.arguments?['tanggal']?.toString() ?? '';
  String get noKendaraan => Get.arguments?['noKendaraan']?.toString() ?? '';

  @override
  void onInit() {
    super.onInit();
    _manager = Get.find<SelisihManager>();
    _loadDiscrepancies();
  }

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC ACTIONS
  // ═══════════════════════════════════════════════════════════════

  /// Refreshes discrepancy list from service.
  Future<void> refreshData() async {
    await _loadDiscrepancies();
  }

  /// Creates a correction order for the given entry.
  ///
  /// Requirement: 7.3
  Future<void> createCorrectionOrder(SelisihEntry entry) async {
    final nonota = entry.nonotaSelisih ?? '';
    if (nonota.isEmpty) return;

    final success =
        await _manager.createCorrectionOrder(nonota, entry.productId);

    if (success) {
      correctionStatus[entry.productId] = true;
      // Refresh to get updated state
      await _loadDiscrepancies();
    }
  }

  /// Fetches detail for a specific product.
  ///
  /// Requirement: 7.4
  Future<void> fetchDetail(SelisihEntry entry) async {
    final detail = await _manager.fetchDetail(entry.productId, noKendaraan);
    if (detail != null) {
      Get.snackbar(
        'Detail: ${detail.productName.isNotEmpty ? detail.productName : entry.productId}',
        'Isi: ${detail.iPcsisi} | Turun: ${detail.iPcsturun} | Selisih: ${detail.iSelisih}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Checks if a correction order already exists for the entry.
  bool hasCorrectionOrder(SelisihEntry entry) {
    // Check from local cache first
    if (correctionStatus.containsKey(entry.productId)) {
      return correctionStatus[entry.productId]!;
    }
    // Check via nonotaSelisih field
    return entry.nonotaSelisih != null && entry.nonotaSelisih!.isNotEmpty;
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadDiscrepancies() async {
    if (tanggal.isEmpty || noKendaraan.isEmpty) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await _manager.getDiscrepancies(tanggal, noKendaraan);
      discrepancies.value = results;

      // Pre-check correction status for each entry
      for (final entry in results) {
        if (entry.nonotaSelisih != null && entry.nonotaSelisih!.isNotEmpty) {
          final has = await _manager.hasCorrectionOrder(
              entry.nonotaSelisih!, entry.productId);
          correctionStatus[entry.productId] = has;
        }
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
