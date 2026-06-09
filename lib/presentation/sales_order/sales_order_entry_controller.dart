import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';
import '../../services/kunci_harga_service.dart';
import '../../services/diskon_akumulasi_service.dart';
import '../../services/promo_poin_service.dart';
import '../../services/promo_harga_sync_service.dart';
import '../../services/crash_reporter.dart';
import '../../services/crash_reporter_so_logging.dart';
import 'mixins/diskon_status_mixin.dart';
import 'mixins/offline_guard_mixin.dart';
import 'payment_bottom_sheet_controller.dart';
import 'widgets/payment_bottom_sheet.dart';
import 'rekap_sales_order_controller.dart';

class SalesOrderEntryController extends GetxController with OfflineGuardMixin, DiskonStatusMixin {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Service references (wired via Get.find in onInit) ─────────
  late final KunciHargaService _kunciHargaService;
  // ignore: unused_field
  late final DiskonAkumulasiService _diskonAkumulasiService;
  // ignore: unused_field
  late final PromoPoinService _promoPoinService;
  // ignore: unused_field
  late final PromoHargaSyncService _promoHargaSyncService;
  late final CrashReporter _crashReporter;

  // ── Feature flag: isFiturAkumulasiAktif from tb_setting ───────
  var isFiturAkumulasiAktif = false.obs;

  // ── Observable session & arguments ───────────────────────────
  var selectedDate = ''.obs;
  var noKendaraan = ''.obs;
  var salesName = ''.obs;
  var salesKel = ''.obs;
  var salesCabang = ''.obs;
  var salesInitial = ''.obs;

  // ── Form choices & lists ──────────────────────────────────────
  var daerahList = <DaerahModel>[].obs;
  var selectedDaerah = ''.obs;

  var customerList = <CustomerModel>[].obs;
  var selectedCustomer = Rxn<CustomerModel>();

  var produkList = <ProdukModel>[].obs;
  var selectedProduct = Rxn<ProdukModel>();

  // ── Cart and active order details ──────────────────────────────
  var nonota = ''.obs;
  var cartItems = <Map<String, dynamic>>[].obs;
  var isEditMode = false.obs;

  // ── Input Fields ──────────────────────────────────────────────
  var qtyInput = 0.obs;
  var pcsInput = 0.obs;
  var isHargaLama = false.obs;
  var isPoinPromo = false.obs;

  // ── BS / Return Inputs ─────────────────────────────────────────
  var isBs = false.obs;
  var bsQtyInput = 0.obs;
  var bsPcsInput = 0.obs;
  var bsSebab = ''.obs;
  var bsSebabKet = ''.obs;
  var bsKodeprod = ''.obs;
  var bsExpdate = ''.obs;

  final List<String> bsSebabOptions = [
    'Pecah',
    'Bocor',
    'Expired',
    'Rusak Segel',
    'Lain-lain',
  ];

  // ── Calculated metrics ─────────────────────────────────────────
  var currentHarga = 0.obs;
  var currentPoin = 0.obs;
  var currentJumlah = 0.obs;
  var currentJumlahPoin = 0.obs;

  var totalBruto = 0.obs;
  var totalNetto = 0.obs;
  var totalPoin = 0.obs;
  var discountPercentage = 0.0.obs;
  var discountAmount = 0.obs;

  // ── Promo / Split state ────────────────────────────────────────
  var kuotaAmbilPcs = 0.obs; // promo limit
  var jmlPcsPromo = 0.obs;  // count already taken in other orders today

  @override
  void onInit() {
    super.onInit();

    // Wire services via GetX dependency injection (Req 1.1, 4.6, 10.4)
    _kunciHargaService = Get.find<KunciHargaService>();
    _diskonAkumulasiService = Get.find<DiskonAkumulasiService>();
    _promoPoinService = Get.find<PromoPoinService>();
    _promoHargaSyncService = Get.find<PromoHargaSyncService>();
    _crashReporter = Get.find<CrashReporter>();

    final args = Get.arguments as Map<String, dynamic>?;
    selectedDate.value = args?['tanggal'] ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    noKendaraan.value = args?['kendaraan'] ?? '';
    
    final editNota = args?['nonota'];
    if (editNota != null) {
      nonota.value = editNota;
      isEditMode.value = true;
    }

    _loadSessionAndData();
    initOfflineGuard();
  }

  @override
  void onClose() {
    disposeOfflineGuard();
    super.onClose();
  }

  Future<void> _loadSessionAndData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      salesName.value = prefs.getString('sales_name') ?? '';
      salesKel.value = prefs.getString('sales_kel') ?? '';
      salesCabang.value = prefs.getString('sales_cabang') ?? '';
      salesInitial.value = prefs.getString('sales_initial') ?? '';
      if (noKendaraan.isEmpty) {
        noKendaraan.value = prefs.getString('kendaraan') ?? '';
      }

      await loadDaerah();
      await loadProducts();

      // Load feature flag isFiturAkumulasiAktif from tb_setting (Req 4.6, 8.5, 8.6)
      await _loadFiturAkumulasiFlag();

      // Check discount status on init (Req 8.1)
      await initDiskonStatus(selectedDate.value);

      if (isEditMode.value) {
        await _loadExistingOrder();
      } else {
        await generateNoNota();
      }
    } catch (e) {
      Get.log('Error _loadSessionAndData: $e');
    }
  }

  /// Loads the isFiturAkumulasiAktif feature flag from tb_setting.
  /// When false, the Diskon Akumulasi button is hidden regardless of
  /// the isDiskonAkumulasiActive API check result. (Req 4.6)
  Future<void> _loadFiturAkumulasiFlag() async {
    try {
      final flagValue = await _dbHelper.getSetting('fitur_akumulasi');
      isFiturAkumulasiAktif.value = flagValue == '1' || flagValue == 'Aktif';
    } catch (e) {
      Get.log('Error loading fitur_akumulasi flag: $e');
      isFiturAkumulasiAktif.value = false;
    }
  }

  /// Whether the Diskon Akumulasi UI should be visible.
  /// Both the API-driven [isDiskonAkumulasiActive] and the feature flag
  /// [isFiturAkumulasiAktif] must be true. (Req 4.6, 8.5, 8.6)
  bool get showDiskonAkumulasi =>
      isDiskonAkumulasiActive.value && isFiturAkumulasiAktif.value;

  // ═══════════════════════════════════════════════════════════════
  // DATA LOADING
  // ═══════════════════════════════════════════════════════════════

  Future<void> loadDaerah() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_daerah', orderBy: 'daerah');
    daerahList.value = res.map((m) => DaerahModel.fromMap(m)).toList();
  }

  Future<void> loadCustomers(String daerahName) async {
    final db = await _dbHelper.database;
    final res = await db.query(
      'tb_customer',
      where: 'daerah = ?',
      whereArgs: [daerahName],
      orderBy: 'nama',
    );
    customerList.value = res.map((m) => CustomerModel.fromMap(m)).toList();
    selectedCustomer.value = null;
    cartItems.clear();
  }

  Future<void> loadProducts() async {
    final db = await _dbHelper.database;
    final res = await db.query('tb_produk', orderBy: 'nama');
    produkList.value = res.map((m) => ProdukModel.fromMap(m)).toList();
  }

  Future<void> generateNoNota() async {
    if (isEditMode.value) return;

    try {
      final db = await _dbHelper.database;
      
      // Parse selectedDate (format: yyyy-MM-dd)
      final parts = selectedDate.value.split('-');
      if (parts.length != 3) return;
      final yearStr = parts[0].substring(2, 4); // "26"
      final monthVal = int.parse(parts[1]);     // 6
      final dayStr = parts[2];                  // "04"

      // Month representation 1 -> A, 2 -> B, ...
      final monthChar = String.fromCharCode(monthVal - 1 + 65);

      final kel1 = salesInitial.value.isNotEmpty ? salesInitial.value : 'K01';
      final prefixPattern = '$monthChar$yearStr$dayStr$kel1';

      // Count existing orders for this pattern
      final res = await db.rawQuery(
        "SELECT nonota FROM tb_order WHERE substr(nonota, 1, ${prefixPattern.length}) = ?",
        [prefixPattern],
      );

      final nextNo = res.length + 1;
      final suffix = nextNo.toString().padLeft(2, '0');
      nonota.value = '$prefixPattern$suffix';
    } catch (e) {
      Get.log('Error generating nonota: $e');
    }
  }

  Future<void> _loadExistingOrder() async {
    try {
      final db = await _dbHelper.database;
      final orderRes = await db.query(
        'tb_order',
        where: 'nonota = ?',
        whereArgs: [nonota.value],
      );

      if (orderRes.isNotEmpty) {
        final order = orderRes.first;
        selectedDaerah.value = order['daerah']?.toString() ?? '';
        await loadCustomers(selectedDaerah.value);
        
        final custId = order['id_cust']?.toString() ?? '';
        selectedCustomer.value = customerList.firstWhereOrNull((c) => c.idCust == custId);
        
        await loadCartItems();
      }
    } catch (e) {
      Get.log('Error _loadExistingOrder: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SELECTION CALLBACKS
  // ═══════════════════════════════════════════════════════════════

  void onDaerahChanged(String daerahName) {
    selectedDaerah.value = daerahName;
    loadCustomers(daerahName);
  }

  void onCustomerChanged(CustomerModel? customer) {
    selectedCustomer.value = customer;
    loadCartItems();
    updateLivePricing();

    // Fetch price locks for this customer (Req 1.1)
    if (customer != null && canPerformOnlineOperation) {
      _kunciHargaService.fetchKunciHarga(customer.idCust);
    }
  }

  void onProductChanged(ProdukModel? product) {
    selectedProduct.value = product;
    updateLivePricing();
    _loadPromoStats();
  }

  // ═══════════════════════════════════════════════════════════════
  // PRICING & PROMO LOGIC
  // ═══════════════════════════════════════════════════════════════

  void updateLivePricing() {
    final product = selectedProduct.value;
    final cust = selectedCustomer.value;
    if (product == null) {
      currentHarga.value = 0;
      currentPoin.value = 0;
      currentJumlah.value = 0;
      currentJumlahPoin.value = 0;
      return;
    }

    final jenisHarga = cust?.jenisHarga ?? '1';

    // 1. Base Price mapping
    int price = 0;
    if (jenisHarga == '1') {
      price = isHargaLama.value ? product.hargalama : product.harga;
    } else if (jenisHarga == '2') {
      price = isHargaLama.value ? product.hargalamaSpreader : product.hargaSpreader;
    } else if (jenisHarga == '3') {
      price = isHargaLama.value ? product.hargalamaModern : product.hargaModern;
    }

    // Check if promo price is active
    if (product.hargapromo.isNotEmpty && product.hargapromo != '0') {
      final cleanPromo = product.hargapromo.replaceAll('.00', '').replaceAll(',00', '');
      price = int.tryParse(cleanPromo) ?? price;
    }

    currentHarga.value = price;

    // 2. Point mapping
    currentPoin.value = isPoinPromo.value ? product.poinPromo : product.poin;

    // 3. Totals
    final totalPcs = (qtyInput.value * product.isipeti) + pcsInput.value;
    currentJumlah.value = totalPcs * currentHarga.value;
    currentJumlahPoin.value = totalPcs * currentPoin.value;
  }

  Future<void> _loadPromoStats() async {
    final product = selectedProduct.value;
    final cust = selectedCustomer.value;
    if (product == null || cust == null) {
      kuotaAmbilPcs.value = 0;
      jmlPcsPromo.value = 0;
      return;
    }

    try {
      final db = await _dbHelper.database;
      // Get the product's promo limit (if any)
      // tb_histori_jualprod stores max limits
      final limitRes = await db.query(
        'tb_histori_jualprod',
        where: 'idcust = ? AND idprod = ?',
        whereArgs: [cust.idCust, product.idProd],
      );

      if (limitRes.isNotEmpty) {
        kuotaAmbilPcs.value = (limitRes.first['ratamaks'] as num? ?? 0).toInt();
      } else {
        kuotaAmbilPcs.value = 0;
      }

      // Count sum of quantities already checked out for this product today
      final promoRes = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(qty * ? + pcs), 0) as total_pcs 
        FROM tb_order_detail 
        WHERE id_cust = ? AND produk = ? AND status <> 'cancel' AND nonota <> ?
        ''',
        [product.isipeti, cust.idCust, product.idProd, nonota.value],
      );

      if (promoRes.isNotEmpty) {
        jmlPcsPromo.value = (promoRes.first['total_pcs'] as num? ?? 0).toInt();
      } else {
        jmlPcsPromo.value = 0;
      }
    } catch (e) {
      Get.log('Error loading promo stats: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // CART OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  Future<void> loadCartItems() async {
    if (selectedCustomer.value == null) {
      cartItems.clear();
      _calculateCartTotals();
      return;
    }

    try {
      final db = await _dbHelper.database;
      final res = await db.rawQuery(
        '''
        SELECT d.*, p.nama as nama_produk, p.isipeti
        FROM tb_order_detail d
        JOIN tb_produk p ON d.produk = p.idprod
        WHERE d.nonota = ? AND d.id_cust = ? AND d.status <> 'cancel'
        ORDER BY d.produk
        ''',
        [nonota.value, selectedCustomer.value!.idCust],
      );
      cartItems.assignAll(res);
      _calculateCartTotals();
    } catch (e) {
      Get.log('Error loading cart items: $e');
    }
  }

  Future<void> addToCart() async {
    final product = selectedProduct.value;
    final cust = selectedCustomer.value;
    if (product == null || cust == null) {
      Get.snackbar('Input Invalid', 'Silakan pilih produk dan customer.');
      return;
    }

    final intisipeti = product.isipeti;
    if (intisipeti > 0 && pcsInput.value >= intisipeti) {
      Get.snackbar('Input Invalid', 'Jumlah maksimal Pcs adalah ${intisipeti - 1}');
      return;
    }

    final totalPcs = (qtyInput.value * intisipeti) + pcsInput.value;
    final bsTotalPcs = (bsQtyInput.value * intisipeti) + bsPcsInput.value;

    if (totalPcs == 0 && bsTotalPcs == 0) {
      Get.snackbar('Input Invalid', 'Jumlah Qty / Pcs tidak boleh kosong.');
      return;
    }

    try {
      final db = await _dbHelper.database;
      
      // Determine pricing splits if promo limit is exceeded
      bool isPromoExceeded = false;
      if (kuotaAmbilPcs.value > 0) {
        final currentTaken = totalPcs + jmlPcsPromo.value;
        if (currentTaken > kuotaAmbilPcs.value) {
          isPromoExceeded = true;
        }
      }

      final dateStr = selectedDate.value;
      final sales = salesName.value;
      final cabang = salesCabang.value;

      if (isPromoExceeded) {
        // Split pricing:
        // Promo limit portion gets promo/old price.
        // Excess gets regular/new price.
        final promoPortion = (kuotaAmbilPcs.value - jmlPcsPromo.value).clamp(0, totalPcs);
        final regularPortion = totalPcs - promoPortion;

        // Old price calculation
        int priceOld = isHargaLama.value ? product.hargalama : product.harga;
        if (cust.jenisHarga == '2') {
          priceOld = isHargaLama.value ? product.hargalamaSpreader : product.hargaSpreader;
        } else if (cust.jenisHarga == '3') {
          priceOld = isHargaLama.value ? product.hargalamaModern : product.hargaModern;
        }

        final qtyOld = promoPortion ~/ intisipeti;
        final pcsOld = promoPortion % intisipeti;
        final jumlahOld = promoPortion * priceOld;
        final pointsOld = (totalPcs > 0) ? (product.poin * promoPortion ~/ intisipeti) : 0;

        // New price calculation
        int priceNew = product.harga;
        if (cust.jenisHarga == '2') {
          priceNew = product.hargaSpreader;
        } else if (cust.jenisHarga == '3') {
          priceNew = product.hargaModern;
        }

        final qtyNew = regularPortion ~/ intisipeti;
        final pcsNew = regularPortion % intisipeti;
        final jumlahNew = regularPortion * priceNew;
        final pointsNew = (totalPcs > 0) ? (product.poin * regularPortion ~/ intisipeti) : 0;

        // Clean out any existing item details for this product first
        await db.delete(
          'tb_order_detail',
          where: 'nonota = ? AND produk = ?',
          whereArgs: [nonota.value, product.idProd],
        );

        // Save old price portion
        if (promoPortion > 0) {
          await db.insert('tb_order_detail', {
            'nonota': nonota.value,
            'produk': product.idProd,
            'qty': qtyOld,
            'pcs': pcsOld,
            'harga': priceOld,
            'jumlah': jumlahOld,
            'poin': product.poin,
            'waktu': DateTime.now().toString().substring(11, 19),
            'printSOS': '0',
            'status': '0',
            'tanggal': dateStr,
            'sales': sales,
            'statSync': '0',
            'id_cust': cust.idCust,
            'diskon': '0',
            'statPromoPoin': 'promo',
            'pointotal': pointsOld,
            'poinplus': 0,
            'bsqty': isBs.value ? bsQtyInput.value : 0,
            'bspcs': isBs.value ? bsPcsInput.value : 0,
            'bssebab': isBs.value ? bsSebab.value : '',
            'bssebabket': isBs.value ? bsSebabKet.value : '',
            'bskodeprod': isBs.value ? bsKodeprod.value : '',
            'bsexpdate': isBs.value ? bsExpdate.value : '',
            'cabang': cabang,
          });
        }

        // Save new price portion
        if (regularPortion > 0) {
          await db.insert('tb_order_detail', {
            'nonota': nonota.value,
            'produk': product.idProd,
            'qty': qtyNew,
            'pcs': pcsNew,
            'harga': priceNew,
            'jumlah': jumlahNew,
            'poin': product.poin,
            'waktu': DateTime.now().toString().substring(11, 19),
            'printSOS': '0',
            'status': '0',
            'tanggal': dateStr,
            'sales': sales,
            'statSync': '0',
            'id_cust': cust.idCust,
            'diskon': '0',
            'statPromoPoin': '',
            'pointotal': pointsNew,
            'poinplus': 0,
            'bsqty': 0,
            'bspcs': 0,
            'bssebab': '',
            'bssebabket': '',
            'bskodeprod': '',
            'bsexpdate': '',
            'cabang': cabang,
          });
        }

      } else {
        // Normal single pricing
        final amount = totalPcs * currentHarga.value;
        final points = (product.poin * totalPcs) ~/ intisipeti;

        // Check if item exists in cart
        final existing = await db.query(
          'tb_order_detail',
          where: 'nonota = ? AND produk = ? AND status <> ?',
          whereArgs: [nonota.value, product.idProd, 'cancel'],
        );

        if (existing.isNotEmpty) {
          await db.update(
            'tb_order_detail',
            {
              'qty': qtyInput.value,
              'pcs': pcsInput.value,
              'harga': currentHarga.value,
              'jumlah': amount,
              'poin': currentPoin.value,
              'pointotal': points,
              'bsqty': isBs.value ? bsQtyInput.value : 0,
              'bspcs': isBs.value ? bsPcsInput.value : 0,
              'bssebab': isBs.value ? bsSebab.value : '',
              'bssebabket': isBs.value ? bsSebabKet.value : '',
              'bskodeprod': isBs.value ? bsKodeprod.value : '',
              'bsexpdate': isBs.value ? bsExpdate.value : '',
            },
            where: 'nonota = ? AND produk = ? AND status <> ?',
            whereArgs: [nonota.value, product.idProd, 'cancel'],
          );
        } else {
          await db.insert('tb_order_detail', {
            'nonota': nonota.value,
            'produk': product.idProd,
            'qty': qtyInput.value,
            'pcs': pcsInput.value,
            'harga': currentHarga.value,
            'jumlah': amount,
            'poin': currentPoin.value,
            'waktu': DateTime.now().toString().substring(11, 19),
            'printSOS': '0',
            'status': '0',
            'tanggal': dateStr,
            'sales': sales,
            'statSync': '0',
            'id_cust': cust.idCust,
            'diskon': '0',
            'statPromoPoin': isPoinPromo.value ? 'promo' : '',
            'pointotal': points,
            'poinplus': 0,
            'bsqty': isBs.value ? bsQtyInput.value : 0,
            'bspcs': isBs.value ? bsPcsInput.value : 0,
            'bssebab': isBs.value ? bsSebab.value : '',
            'bssebabket': isBs.value ? bsSebabKet.value : '',
            'bskodeprod': isBs.value ? bsKodeprod.value : '',
            'bsexpdate': isBs.value ? bsExpdate.value : '',
            'cabang': cabang,
          });
        }
      }

      await loadCartItems();
      
      // Clear product input fields
      selectedProduct.value = null;
      qtyInput.value = 0;
      pcsInput.value = 0;
      isBs.value = false;
      bsQtyInput.value = 0;
      bsPcsInput.value = 0;
      bsSebab.value = '';
      bsSebabKet.value = '';
      bsKodeprod.value = '';
      bsExpdate.value = '';
      
      Get.snackbar('Sukses', 'Produk berhasil ditambahkan ke keranjang.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan produk ke keranjang: $e');
    }
  }

  Future<void> deleteCartItem(String produkId) async {
    try {
      final db = await _dbHelper.database;
      // Mark details as cancelled
      await db.update(
        'tb_order_detail',
        {'status': 'cancel', 'statSync': '0'},
        where: 'nonota = ? AND produk = ?',
        whereArgs: [nonota.value, produkId],
      );
      await loadCartItems();
      Get.snackbar('Sukses', 'Produk dihapus dari keranjang.');
    } catch (e) {
      Get.log('Error deleting item: $e');
    }
  }

  Future<void> _calculateCartTotals() async {
    int bruto = 0;
    int pts = 0;

    for (var item in cartItems) {
      bruto += (item['jumlah'] as num? ?? 0).toInt();
      pts += (item['pointotal'] as num? ?? 0).toInt();
    }

    totalBruto.value = bruto;
    totalPoin.value = pts;

    // Apply discount based on point brackets
    try {
      final db = await _dbHelper.database;
      final discRes = await db.rawQuery(
        '''
        SELECT diskon 
        FROM tb_diskon 
        WHERE ? <= poinsampai AND ? >= poindari 
        LIMIT 1
        ''',
        [pts, pts],
      );

      if (discRes.isNotEmpty) {
        discountPercentage.value = (discRes.first['diskon'] as num? ?? 0.0).toDouble();
      } else {
        discountPercentage.value = 0.0;
      }
    } catch (e) {
      discountPercentage.value = 0.0;
      Get.log('Error calculating discount percentage: $e');
    }

    final dJmlDiskon = bruto * (discountPercentage.value / 100);
    discountAmount.value = dJmlDiskon.floor();
    totalNetto.value = bruto - discountAmount.value;
  }

  // ═══════════════════════════════════════════════════════════════
  // CHECKOUT & SAVE ORDER
  // ═══════════════════════════════════════════════════════════════

  /// Opens the PaymentBottomSheet on checkout tap (Req 3.1).
  ///
  /// The sheet runs [validateDetailVsHeader] before enabling confirmation.
  /// On confirm, calls [saveSalesOrder] with the chosen payment data.
  Future<void> showCheckout() async {
    final cust = selectedCustomer.value;
    if (cust == null || cartItems.isEmpty) {
      Get.snackbar('Checkout Invalid', 'Silakan pilih customer dan isi keranjang.');
      return;
    }

    // Load bank list from tb_bank_cust for EDC/Transfer display (Req 3.4)
    List<String> bankList = [];
    try {
      final db = await _dbHelper.database;
      final bankRes = await db.query('tb_bank_cust', orderBy: 'nama');
      bankList = bankRes.map((r) => r['nama']?.toString() ?? '').where((s) => s.isNotEmpty).toList();
    } catch (e) {
      Get.log('Error loading bank list: $e');
    }

    // Show payment bottom sheet with validation (Req 3.1, 3.3)
    PaymentBottomSheet.show(
      cartItems: cartItems.toList(),
      orderHeaderBruto: totalBruto.value,
      headerDiskon: discountAmount.value.toDouble(),
      bankList: bankList,
      transactionTotal: totalNetto.value,
      onConfirm: () {
        Get.back(); // Close bottom sheet
        final paymentController = Get.find<PaymentBottomSheetController>();
        final paymentData = paymentController.getPaymentData();
        _saveOrderWithPayment(paymentData);
      },
      onDismiss: () {
        Get.back(); // Close bottom sheet without saving (Req 3.7)
      },
    );
  }

  /// Saves the order with payment data from the PaymentBottomSheet.
  /// Logs crash context before the database save (Req 10.4).
  Future<void> _saveOrderWithPayment(Map<String, dynamic> paymentData) async {
    final cust = selectedCustomer.value;
    if (cust == null) return;

    final caraBayar = paymentData['cara_bayar_1']?.toString() ?? 'Tunai';

    // Log order context to CrashReporter BEFORE database save (Req 10.4)
    try {
      _crashReporter.logOrderContext(
        cartItems: cartItems.toList(),
        totalBarang: cartItems.length,
        subTotal: totalBruto.value,
        total: totalNetto.value,
        metodeBayar: caraBayar,
      );
    } catch (_) {
      // Swallow logging exceptions silently (Req 10.7)
    }

    await saveSalesOrder(caraBayar, '', paymentData: paymentData);
  }

  Future<void> saveSalesOrder(String caraBayar, String keterangan, {Map<String, dynamic>? paymentData}) async {
    final cust = selectedCustomer.value;
    if (cust == null || cartItems.isEmpty) {
      Get.snackbar('Checkout Invalid', 'Silakan pilih customer dan isi keranjang.');
      return;
    }

    // Log order context to CrashReporter BEFORE database save (Req 10.4)
    // Only if not already logged via _saveOrderWithPayment
    if (paymentData == null) {
      try {
        _crashReporter.logOrderContext(
          cartItems: cartItems.toList(),
          totalBarang: cartItems.length,
          subTotal: totalBruto.value,
          total: totalNetto.value,
          metodeBayar: caraBayar,
        );
      } catch (_) {
        // Swallow logging exceptions silently (Req 10.7)
      }
    }

    try {
      final db = await _dbHelper.database;
      
      final dateStr = selectedDate.value;
      final nowStr = DateTime.now().toString();

      // Extract payment details if provided (Req 3.6)
      final bank = paymentData?['bank']?.toString() ?? '';
      final bukti = paymentData?['bukti']?.toString() ?? '';

      // Check if order header exists
      final existingHeader = await db.query(
        'tb_order',
        where: 'nonota = ?',
        whereArgs: [nonota.value],
      );

      if (existingHeader.isNotEmpty) {
        await db.update(
          'tb_order',
          {
            'kelilingan': noKendaraan.value,
            'id_cust': cust.idCust,
            'daerah': selectedDaerah.value,
            'customer': cust.nama,
            'totalTransaksi': totalNetto.value,
            'totalBayar': totalNetto.value,
            'caraBayar': caraBayar,
            'diskon': discountAmount.value.toString(),
            'waktu_akhir': nowStr,
            'statusSync': '0',
            'totalpoin': totalPoin.value,
            'bruto': totalBruto.value,
            'keterangan': keterangan,
            'bank': bank,
            'bukti': bukti,
          },
          where: 'nonota = ?',
          whereArgs: [nonota.value],
        );
      } else {
        await db.insert('tb_order', {
          'tgl': dateStr,
          'nonota': nonota.value,
          'kelilingan': noKendaraan.value,
          'id_cust': cust.idCust,
          'daerah': selectedDaerah.value,
          'customer': cust.nama,
          'totalTransaksi': totalNetto.value,
          'totalBayar': totalNetto.value,
          'caraBayar': caraBayar,
          'diskon': discountAmount.value.toString(),
          'waktu_awal': nowStr,
          'waktu_akhir': nowStr,
          'statusSync': '0',
          'totalpoin': totalPoin.value,
          'bruto': totalBruto.value,
          'keterangan': keterangan,
          'sales': salesName.value,
          'cabang': salesCabang.value,
          'bank': bank,
          'bukti': bukti,
        });
      }

      // Sync rekap order in dashboard list
      final rekapController = Get.find<RekapSalesOrderController>();
      await rekapController.loadLocalOrders();

      Get.back();
      Get.snackbar('Sukses', 'Sales Order ${nonota.value} berhasil disimpan.');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyimpan Sales Order: $e');
    }
  }
}
