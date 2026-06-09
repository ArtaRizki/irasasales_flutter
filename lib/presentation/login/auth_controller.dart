import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';
import '../../data/providers/api_provider.dart';
import '../../app/routes.dart';

/// Handles authentication flow, mirroring LoginActivity.java.
/// Manages: user selection, password check, sync chain, navigation.
class AuthController extends GetxController {
  final ApiProvider _api = Get.find<ApiProvider>();
  final DatabaseHelper _db = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────
  final isLoading = false.obs;
  final isOffline = false.obs;
  final isConnected = true.obs;
  final errorMessage = ''.obs;
  final syncStatus = ''.obs;

  final users = <KelilinganModel>[].obs;
  final selectedUser = Rxn<KelilinganModel>();
  final kendaraanList = <KendaraanInitModel>[].obs;
  final selectedKendaraan = ''.obs;
  final driver = ''.obs;

  final passwordController = TextEditingController();
  // ignore: unused_field - will be used in later phases
  String _salesName = '';
  // ignore: unused_field - will be used in later phases
  String _settingKel = '';
  // ignore: unused_field - will be used in later phases
  String _cabang = '';
  // ignore: unused_field - will be used in later phases
  String _tampilSetting = '';
  String _hpLokal = '';
  String _tanggal = '';
  final String _versionHp = '5.0.5'; // Will be set from package info

  @override
  void onInit() {
    super.onInit();
    _initSettings();
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _initSettings() async {
    isLoading.value = true;
    try {
      // Configure API base URL from drv_prd/drv_dev (like native ApiClient.java)
      final apiDevStatus = await _db.getSetting('api_dev');
      final isDev = apiDevStatus == 'Aktif';
      final urlKey = isDev ? 'drv_dev' : 'drv_prd';
      final baseFromSetting = await _db.getSetting(urlKey);

      if (baseFromSetting.isNotEmpty) {
        _api.setBaseUrl(baseFromSetting);
      } else {
        // Fallback defaults matching native cekSettingUtama
        _api.setBaseUrl(isDev ? 'http://dev.irasa.co.id' : 'http://api.irasa.co.id');
      }

      _hpLokal = await _db.getSetting('no_hp');
      isOffline.value = (await _db.getSetting('offline_mode')) == 'Aktif';

      // Set today's date
      final now = DateTime.now();
      _tanggal =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      if (isOffline.value) {
        await _loadOffline();
      } else {
        await _loadOnline();
      }
    } catch (e) {
      errorMessage.value = 'Gagal inisialisasi: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // OFFLINE MODE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadOffline() async {
    syncStatus.value = 'Mode Offline';
    // Load users from local SQLite
    final db = await _db.database;
    final result = await db.query('tb_kelilingan', orderBy: 'kel');
    users.value = result.map((m) => KelilinganModel.fromMap(m)).toList();
    if (users.isNotEmpty) {
      selectedUser.value = users.first;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ONLINE MODE — mirrors LoginActivity.java sync chain
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadOnline() async {
    try {
      // Step 1: Sync sales setting
      syncStatus.value = 'Mengambil data sales...';
      final setting = await _api.syncSalesSetting(_hpLokal);
      if (setting == null || setting.namaSales.isEmpty) {
        errorMessage.value = 'Data sales setting gagal';
        return;
      }
      _salesName = setting.namaSales;
      _tampilSetting = setting.tampilSetting;
      _settingKel = setting.kel;
      _cabang = setting.cabang;

      // Step 2: Sales init (version check + kendaraan)
      syncStatus.value = 'Inisialisasi login...';
      final init =
          await _api.salesInit(_tanggal, _hpLokal, _salesName, _versionHp);
      if (init == null) {
        errorMessage.value = 'Gagal inisialisasi login';
        return;
      }

      // Check version compatibility
      final versionServer = init.salesVer.trim();
      if (_versionHp != versionServer && versionServer.isNotEmpty) {
        errorMessage.value = 'Terdapat versi baru $versionServer. Silakan perbarui aplikasi.';
        return;
      }

      // Check phone registration
      final hpServer = init.nohpServer.trim();
      if (_hpLokal != hpServer && hpServer.isNotEmpty) {
        errorMessage.value = 'Hari ini login $_salesName sudah teregistrasi di no HP $hpServer';
        return;
      }

      kendaraanList.value = init.kendaraan;
      if (init.kendaraan.isNotEmpty) {
        selectedKendaraan.value = init.kendaraan.first.nokend;
        driver.value = init.kendaraan.first.driver;
      }

      // Step 3: Sync master data chain
      await _syncMasterData();

      // Load users from local DB after sync
      final db = await _db.database;
      final result = await db.query('tb_kelilingan', orderBy: 'kel');
      users.value = result.map((m) => KelilinganModel.fromMap(m)).toList();
      if (users.isNotEmpty) {
        selectedUser.value = users.first;
      }

      syncStatus.value = 'Siap login';
      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'Gagal terhubung ke server: $e';
    }
  }

  Future<void> _syncMasterData() async {
    final db = await _db.database;

    // Sync daerah
    syncStatus.value = 'Sinkronisasi daerah...';
    final daerahList = await _api.syncDaerah();
    for (final d in daerahList) {
      final existing = await db.query('tb_daerah',
          where: 'daerah = ?', whereArgs: [d.daerah]);
      if (existing.isEmpty) {
        await db.insert('tb_daerah', d.toMap());
      } else {
        await db.update('tb_daerah', d.toMap(),
            where: 'daerah = ?', whereArgs: [d.daerah]);
      }
    }

    // Sync diskon
    syncStatus.value = 'Sinkronisasi diskon...';
    final diskonList = await _api.syncDiskon(_tanggal);
    await db.delete('tb_diskon');
    for (final d in diskonList) {
      await db.insert('tb_diskon', d.toMap());
    }

    // Sync produk
    syncStatus.value = 'Sinkronisasi produk...';
    final produkList = await _api.syncProduk(_tanggal);
    for (final p in produkList) {
      final existing = await db.query('tb_produk',
          where: 'idprod = ?', whereArgs: [p.idProd]);
      if (existing.isEmpty) {
        await db.insert('tb_produk', p.toMap());
      } else {
        await db.update('tb_produk', p.toMap(),
            where: 'idprod = ?', whereArgs: [p.idProd]);
      }
    }

    // Sync kelilingan (users)
    syncStatus.value = 'Sinkronisasi pengguna...';
    final kelilinganList = await _api.syncKelilingan();
    for (final k in kelilinganList) {
      final existing = await db.query('tb_kelilingan',
          where: 'login = ?', whereArgs: [k.login]);
      if (existing.isEmpty) {
        await db.insert('tb_kelilingan', k.toMap());
      } else {
        await db.update('tb_kelilingan', k.toMap(),
            where: 'login = ?', whereArgs: [k.login]);
      }
    }

    syncStatus.value = 'Sinkronisasi selesai';
  }

  // ═══════════════════════════════════════════════════════════════
  // LOGIN ACTION
  // ═══════════════════════════════════════════════════════════════

  Future<void> login() async {
    if (selectedUser.value == null) {
      errorMessage.value = 'Pilih user terlebih dahulu';
      return;
    }

    final password = passwordController.text.trim();
    if (password.isEmpty) {
      errorMessage.value = 'Password tidak boleh kosong';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = selectedUser.value!;

      // Verify password against local DB (mirrors KelilinganTable.getPassword)
      final db = await _db.database;
      final result = await db.query(
        'tb_kelilingan',
        columns: ['sandi'],
        where: 'login = ?',
        whereArgs: [user.login],
      );

      if (result.isEmpty) {
        errorMessage.value = 'User tidak ditemukan';
        return;
      }

      final storedPassword = result.first['sandi']?.toString() ?? '';
      if (storedPassword != password) {
        errorMessage.value = 'Password salah';
        return;
      }

      // Save session data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sales_name', user.nama);
      await prefs.setString('sales_kel', user.kel);
      await prefs.setString('sales_cabang', user.cabang);
      await prefs.setString('sales_initial', user.initial);
      await prefs.setString('kendaraan', selectedKendaraan.value);
      await prefs.setString('driver', driver.value);
      await prefs.setString('tanggal', _tanggal);

      await _db.setSetting('sales', user.nama);
      await _db.setSetting('kode_kelilingan', user.kel);
      await _db.setSetting('cabang', user.cabang);

      // Navigate to dashboard
      Get.offAllNamed(AppRoutes.dashboard);
    } catch (e) {
      errorMessage.value = 'Gagal login: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void selectUser(KelilinganModel? user) {
    selectedUser.value = user;
  }

  void toggleOffline(bool value) async {
    isOffline.value = value;
    await _db.setSetting('offline_mode', value ? 'Aktif' : 'Mati');
    _initSettings();
  }
}
