import 'package:get/get.dart';

import '../../services/lembar_kelilingan_service.dart';

/// Controller for the Lembar Kelilingan (Route Sheet) view.
///
/// Wraps the LembarKelilinganService and exposes reactive state
/// for the view to consume. Handles tab navigation and refresh logic.
///
/// Requirements: 2.2, 2.5, 2.7
class LembarKelilinganController extends GetxController {
  late final LembarKelilinganService _service;

  // ── Observable state ─────────────────────────────────────────────────────
  var currentTab = 0.obs;

  // Parameters passed via Get.arguments
  String get tanggal => Get.arguments?['tanggal']?.toString() ?? '';
  String get noKendaraan => Get.arguments?['noKendaraan']?.toString() ?? '';

  @override
  void onInit() {
    super.onInit();
    _service = Get.find<LembarKelilinganService>();
    _loadData();
  }

  // ── Delegated accessors ──────────────────────────────────────────────────

  bool get isLoading => _service.isLoading.value;
  String get lastError => _service.lastError.value;

  Map<String, List<Map<String, dynamic>>> get categorizedEntries =>
      _service.getCategorizedEntries();

  Map<String, int> get summaryTotals => _service.getSummaryTotals();

  List<Map<String, dynamic>> get unmatchedEntries =>
      _service.getUnmatchedEntries();

  // ── Actions ──────────────────────────────────────────────────────────────

  void changeTab(int index) {
    currentTab.value = index;
  }

  Future<void> refreshData() async {
    await _loadData();
  }

  Future<void> _loadData() async {
    if (tanggal.isNotEmpty && noKendaraan.isNotEmpty) {
      await _service.fetchLembarKelilingan(tanggal, noKendaraan);
    }
  }
}
