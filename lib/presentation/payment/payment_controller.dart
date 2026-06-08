import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

class PaymentController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────────
  var selectedCustomer = Rxn<CustomerModel>();
  var paymentAmount = 0.obs;
  var paymentMethod = ''.obs;
  var bankAccount = ''.obs;
  var proofReference = ''.obs;
  var outstandingBalance = 0.obs;

  // ── Session data ─────────────────────────────────────────────────
  var nokend = ''.obs;
  var salesName = ''.obs;
  var salesKel = ''.obs;
  var salesCabang = ''.obs;

  // ── Invoice reference (from billing navigation) ──────────────────
  var nonota = ''.obs;
  var tglnota = ''.obs;

  // ── Lists ────────────────────────────────────────────────────────
  var customerList = <CustomerModel>[].obs;
  var bankList = <String>[].obs;

  // ── Saved payment display ────────────────────────────────────────
  var savedPaymentDetails = Rxn<Map<String, dynamic>>();

  // ── Loading state ────────────────────────────────────────────────
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSessionData();
    _loadBankList();
    _loadCustomers();
    _handleArguments();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    salesName.value = prefs.getString('sales_name') ?? '';
    nokend.value = prefs.getString('kendaraan') ?? '';
    salesKel.value = prefs.getString('sales_kel') ?? '';
    salesCabang.value = prefs.getString('sales_cabang') ?? '';
  }

  Future<void> _loadBankList() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query('tb_bank_cust', orderBy: 'nama');
      bankList.value = result.map((r) => r['nama']?.toString() ?? '').toList();
    } catch (e) {
      Get.log('Error loading bank list: $e');
    }
  }

  Future<void> _loadCustomers() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query('tb_customer', orderBy: 'nama');
      customerList.value = result.map((m) => CustomerModel.fromMap(m)).toList();
    } catch (e) {
      Get.log('Error loading customers: $e');
    }
  }

  void _handleArguments() {
    final args = Get.arguments as Map<String, dynamic>?;
    if (args == null) return;

    // Pre-fill from Billing module navigation
    if (args.containsKey('idcust')) {
      final idcust = args['idcust']?.toString() ?? '';
      if (idcust.isNotEmpty) {
        // Find customer from list after it loads
        ever(customerList, (_) {
          if (selectedCustomer.value == null && idcust.isNotEmpty) {
            final found = customerList.firstWhereOrNull((c) => c.idCust == idcust);
            if (found != null) {
              selectedCustomer.value = found;
            }
          }
        });
      }
    }

    if (args.containsKey('customer') && args.containsKey('idcust')) {
      // Direct customer model setup from arguments
      final custName = args['customer']?.toString() ?? '';
      final custId = args['idcust']?.toString() ?? '';
      if (custId.isNotEmpty) {
        selectedCustomer.value = CustomerModel(idCust: custId, nama: custName);
      }
    }

    if (args.containsKey('nonota')) {
      nonota.value = args['nonota']?.toString() ?? '';
    }

    if (args.containsKey('tglnota')) {
      tglnota.value = args['tglnota']?.toString() ?? '';
    }

    if (args.containsKey('outstanding')) {
      final outstanding = args['outstanding'];
      if (outstanding is int) {
        outstandingBalance.value = outstanding;
      } else {
        outstandingBalance.value = int.tryParse(outstanding?.toString() ?? '0') ?? 0;
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // CUSTOMER SELECTION
  // ═══════════════════════════════════════════════════════════════

  void onCustomerSelected(CustomerModel customer) {
    selectedCustomer.value = customer;
  }

  // ═══════════════════════════════════════════════════════════════
  // VALIDATION
  // ═══════════════════════════════════════════════════════════════

  bool validatePayment() {
    if (selectedCustomer.value == null) {
      Get.snackbar('Validasi Gagal', 'Silakan pilih customer.');
      return false;
    }

    if (paymentAmount.value < 1) {
      Get.snackbar('Validasi Gagal', 'Jumlah pembayaran minimal 1.');
      return false;
    }

    if (paymentMethod.value.isEmpty) {
      Get.snackbar('Validasi Gagal', 'Silakan pilih metode pembayaran.');
      return false;
    }

    // EDC-specific validation
    if (paymentMethod.value == 'EDC') {
      if (bankAccount.value.isEmpty) {
        Get.snackbar('Validasi Gagal', 'Nama bank wajib diisi untuk metode EDC.');
        return false;
      }
      if (proofReference.value.length < 10) {
        Get.snackbar(
          'Validasi Gagal',
          'Bukti pembayaran EDC minimal 10 karakter.',
        );
        return false;
      }
    }

    // Payment amount must equal outstanding balance
    if (outstandingBalance.value > 0 && paymentAmount.value != outstandingBalance.value) {
      Get.snackbar(
        'Validasi Gagal',
        'Jumlah pembayaran harus sama dengan sisa tagihan (${outstandingBalance.value}).',
      );
      return false;
    }

    return true;
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE PAYMENT
  // ═══════════════════════════════════════════════════════════════

  Future<void> savePayment() async {
    if (!validatePayment()) return;

    isLoading.value = true;

    try {
      final db = await _dbHelper.database;
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final waktuStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

      // Determine payment type columns based on method
      String bayarTunai = '0';
      String bayarBank = '0';
      String bayarTransfer = '0';

      switch (paymentMethod.value) {
        case 'Tunai':
          bayarTunai = paymentAmount.value.toString();
          break;
        case 'EDC':
          bayarBank = paymentAmount.value.toString();
          break;
        case 'Transfer':
          bayarTransfer = paymentAmount.value.toString();
          break;
        case 'QRIS':
          bayarTransfer = paymentAmount.value.toString();
          break;
      }

      final paymentData = {
        'tglbayar': dateStr,
        'nokend': nokend.value,
        'tglnota': tglnota.value,
        'nonota': nonota.value,
        'idcust': selectedCustomer.value!.idCust,
        'jmlbayar': paymentAmount.value,
        'cabang': salesCabang.value,
        'idcustcab': selectedCustomer.value!.idCust,
        'bayar_tunai': bayarTunai,
        'bayar_bank': bayarBank,
        'bayar_transfer': bayarTransfer,
        'banknorek': bankAccount.value,
        'nobuktibayar': proofReference.value,
        'custbank': bankAccount.value,
        'statSync': '0',
        'waktu': waktuStr,
        'kel': salesKel.value,
        'idtagihan': nonota.value,
        'jmlcetak': 0,
      };

      await db.insert('tb_bayar_tagihan', paymentData);

      // Store saved payment details for display
      savedPaymentDetails.value = {
        'customer': selectedCustomer.value!.nama,
        'idcust': selectedCustomer.value!.idCust,
        'date': dateStr,
        'amount': paymentAmount.value,
        'method': paymentMethod.value,
        'bankRef': bankAccount.value,
        'proofRef': proofReference.value,
        'nonota': nonota.value,
      };

      isLoading.value = false;
      Get.snackbar('Sukses', 'Pembayaran berhasil disimpan.');
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Gagal menyimpan pembayaran: $e');
    }
  }
}
