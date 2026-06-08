import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';
import '../../app/routes.dart';

/// Controller for the Billing module.
///
/// Loads outstanding invoices from tb_tagihan filtered by the current
/// kelilingan route, displays invoice details and recap grouped by
/// customer/payment status, and navigates to Payment with pre-filled data.
///
/// Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6
class BillingController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────────
  var invoiceList = <DataTagihan>[].obs;
  var selectedInvoice = Rxn<DataTagihan>();
  var isLoading = false.obs;
  var kelilingan = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSessionData();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    kelilingan.value = prefs.getString('sales_kel') ?? '';
    await loadOutstandingInvoices();
  }

  // ═══════════════════════════════════════════════════════════════
  // LOAD INVOICES
  // ═══════════════════════════════════════════════════════════════

  /// Loads outstanding invoices from tb_tagihan where sisa > 0,
  /// filtered by the current kelilingan route, sorted by customer name.
  ///
  /// Requirement 5.1: Display invoices with outstanding balance > 0
  /// for customers assigned to the Sales_Rep's current kelilingan route.
  Future<void> loadOutstandingInvoices() async {
    isLoading.value = true;

    try {
      final db = await _dbHelper.database;

      final results = await db.query(
        'tb_tagihan',
        where: 'sisa > 0 AND cabang = ?',
        whereArgs: [kelilingan.value],
        orderBy: 'customer ASC',
      );

      invoiceList.value =
          results.map((map) => DataTagihan.fromMap(map)).toList();
    } catch (e) {
      Get.log('Error loading outstanding invoices: $e');
      invoiceList.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // INVOICE DETAIL
  // ═══════════════════════════════════════════════════════════════

  /// Selects an invoice for detail display.
  ///
  /// Requirement 5.2: Display nota number, date, customer name,
  /// original amount, amount paid, remaining balance.
  void selectInvoice(DataTagihan invoice) {
    selectedInvoice.value = invoice;
  }

  /// Clears the selected invoice (back to list).
  void clearSelection() {
    selectedInvoice.value = null;
  }

  // ═══════════════════════════════════════════════════════════════
  // RECAP VIEW
  // ═══════════════════════════════════════════════════════════════

  /// Returns invoices grouped by customer for the recap view.
  ///
  /// Requirement 5.3: Summary grouped by customer and payment status.
  Map<String, List<DataTagihan>> get invoicesGroupedByCustomer {
    final map = <String, List<DataTagihan>>{};
    for (final invoice in invoiceList) {
      final key = invoice.customer.isNotEmpty ? invoice.customer : invoice.idcust;
      map.putIfAbsent(key, () => []).add(invoice);
    }
    return map;
  }

  /// Returns the payment status label for an invoice.
  /// "Belum Bayar" = unpaid (jmlBayar == 0)
  /// "Bayar Sebagian" = partially paid (jmlBayar > 0 && sisa > 0)
  String getPaymentStatus(DataTagihan invoice) {
    if (invoice.jmlBayar == 0) {
      return 'Belum Bayar';
    }
    return 'Bayar Sebagian';
  }

  // ═══════════════════════════════════════════════════════════════
  // NAVIGATION
  // ═══════════════════════════════════════════════════════════════

  /// Navigates to Payment module with pre-filled invoice data.
  ///
  /// Requirement 5.4: Navigate to Payment with customer, nota number,
  /// invoice date, and outstanding balance pre-filled.
  Future<void> navigateToPayment(DataTagihan invoice) async {
    Get.toNamed(
      AppRoutes.payment,
      arguments: {
        'idcust': invoice.idcust,
        'customer': invoice.customer,
        'nonota': invoice.nonota,
        'tglnota': invoice.tglnota,
        'outstanding': invoice.sisa,
      },
    );
  }
}
