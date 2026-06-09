import 'dart:io';

import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Central SQLite database helper mirroring SQLiteTable.java from the Java app.
/// Uses sqflite for raw SQL execution to maintain schema parity.
class DatabaseHelper {
  static const String _dbName = 'PenjualanDB';
  static const int _dbVersion = 3; // v3: extended tb_promo_poin with tgl_mulai, tgl_akhir, sisapromopoin

  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._();

  static DatabaseHelper get instance {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Default lokasi di direktori Download Android
    const downloadDir = '/storage/emulated/0/Download';
    try {
      final dir = Directory(downloadDir);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
    } catch (e) {
      // Permission denied or directory creation failed — log but proceed.
      // openDatabase will throw a clearer error if the path is inaccessible.
      Get.log('[DatabaseHelper] Cannot create download dir: $e');
    }
    final path = join(downloadDir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── Master tables ──────────────────────────────────────────────
    await db.execute(_createTableProduk);
    await db.execute(_createTableDaerah);
    await db.execute(_createTableCustomer);
    await db.execute(_createTableCustomerDraft);
    await db.execute(_createTableKelilingan);
    await db.execute(_createTableKendaraan);
    await db.execute(_createTableDiskon);
    await db.execute(_createTableBankCust);
    await db.execute(_createTableBankJual);
    await db.execute(_createTableKota);
    await db.execute(_createTableHistoriJualprod);
    await db.execute(_createTablePromoPoin);
    await db.execute(_createTableSetting);

    // ── Transaction tables (Sales Order) ───────────────────────────
    await db.execute(_createTableOrder);
    await db.execute(_createTableOrderDetail);
    await db.execute(_createTableHeader);
    await db.execute(_createTableDetail);
    await db.execute(_createTableSalesRekap);

    // ── Transaction tables (Nota/Invoice) ─────────────────────────
    await db.execute(_createTableCalc);
    await db.execute(_createTableCalcDetail);

    // ── Transaction tables (Sample) ───────────────────────────────
    await db.execute(_createTableSampel);
    await db.execute(_createTableSampelDetail);
    await db.execute(_createTableSampelKdprod);
    await db.execute(_createTableConfirmSampel);

    // ── Transaction tables (Marketing Sample) ────────────────────
    await db.execute(_createTableSampelMarketing);
    await db.execute(_createTableSampelMarketingDetail);

    // ── Attendance table ─────────────────────────────────────────
    await db.execute(_createTableAbsen);

    // ── Operational tables ────────────────────────────────────────
    await db.execute(_createTableLogs);
    await db.execute(_createTableBayarTagihan);
    await db.execute(_createTableTagihan);
    await db.execute(_createTablePkb);
    await db.execute(_createTableDenominasi);
    await db.execute(_createTableBiayaRider);
    await db.execute(_createTableBiayaRiderRinci);
    await db.execute(_createTableKodeProduksi);
    await db.execute(_createTableUbahkunjung);
    await db.execute(_createTableUbahkunjungDetail);
    await db.execute(_createTableSelisih);
    await db.execute(_createTableHadiah);

    // ── Native feature gap tables (v2) ────────────────────────────
    await db.execute(_createTableKunciHarga);
    await db.execute(_createTableLembarKelilingan);
    await db.execute(_createTablePromoHargaTrack);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(_createTableKunciHarga);
      await db.execute(_createTableLembarKelilingan);
      await db.execute(_createTablePromoHargaTrack);
    }
    if (oldVersion < 3) {
      // Extend tb_promo_poin with start/end date and remaining quota columns
      await db.execute('ALTER TABLE tb_promo_poin ADD COLUMN tgl_mulai VARCHAR DEFAULT \'\'');
      await db.execute('ALTER TABLE tb_promo_poin ADD COLUMN tgl_akhir VARCHAR DEFAULT \'\'');
      await db.execute('ALTER TABLE tb_promo_poin ADD COLUMN sisapromopoin INT DEFAULT 0');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // TABLE DEFINITIONS
  // Mapped directly from SQLiteTable.java CREATE_TABLE_* constants
  // ═══════════════════════════════════════════════════════════════

  static const String _createTableProduk = '''
    CREATE TABLE IF NOT EXISTS tb_produk (
      idprod VARCHAR NOT NULL DEFAULT '',
      kategori VARCHAR DEFAULT '',
      harga INT DEFAULT 0,
      harga_spreader INT DEFAULT 0,
      harga_modern INT DEFAULT 0,
      isipeti INT DEFAULT 0,
      isiperball INT DEFAULT 0,
      poin INT DEFAULT 0,
      poinmulai VARCHAR DEFAULT '',
      poinrentang INT DEFAULT 0,
      poinpromo INT DEFAULT 0,
      poinberlaku INT DEFAULT 0,
      nama VARCHAR DEFAULT '',
      hargalama INT DEFAULT 0,
      hargalama_spreader INT DEFAULT 0,
      hargalama_modern INT DEFAULT 0,
      hargamulai VARCHAR DEFAULT '',
      hargaper VARCHAR DEFAULT '',
      hargapromo VARCHAR DEFAULT '',
      hargafree INT DEFAULT 0,
      hargafreeper VARCHAR DEFAULT '',
      tonage FLOAT DEFAULT 0.00,
      acc_hargamulai VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableDaerah = '''
    CREATE TABLE IF NOT EXISTS tb_daerah (
      iddaerah VARCHAR NOT NULL DEFAULT '',
      daerah VARCHAR DEFAULT '',
      nminggu INT DEFAULT 0
    )
  ''';

  static const String _createTableCustomer = '''
    CREATE TABLE IF NOT EXISTS tb_customer (
      id_cust VARCHAR NOT NULL DEFAULT '',
      nama VARCHAR DEFAULT '',
      daerah VARCHAR DEFAULT '',
      npwp VARCHAR DEFAULT '',
      telp1 VARCHAR DEFAULT '',
      telp2 VARCHAR DEFAULT '',
      ktp_nik VARCHAR DEFAULT '',
      is_ro VARCHAR DEFAULT '',
      is_ro_noo VARCHAR DEFAULT '',
      jenis_harga VARCHAR DEFAULT '',
      jenis_harga_alias VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableCustomerDraft = '''
    CREATE TABLE IF NOT EXISTS tb_customer_draft (
      id_cust VARCHAR NOT NULL DEFAULT '',
      nama VARCHAR DEFAULT '',
      daerah VARCHAR DEFAULT '',
      npwp VARCHAR DEFAULT '',
      telp1 VARCHAR DEFAULT '',
      telp2 VARCHAR DEFAULT '',
      ktp_nik VARCHAR DEFAULT '',
      is_ro VARCHAR DEFAULT '',
      is_ro_noo VARCHAR DEFAULT '',
      jenis_harga VARCHAR DEFAULT '',
      jenis_harga_alias VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableKelilingan = '''
    CREATE TABLE IF NOT EXISTS tb_kelilingan (
      login VARCHAR NOT NULL DEFAULT '',
      nama VARCHAR DEFAULT '',
      sandi VARCHAR DEFAULT '',
      tingkat VARCHAR DEFAULT '',
      kel VARCHAR DEFAULT '',
      initial VARCHAR DEFAULT '',
      nohp VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableKendaraan = '''
    CREATE TABLE IF NOT EXISTS tb_kendaraan (
      nokend VARCHAR NOT NULL,
      alias VARCHAR DEFAULT '',
      bbm VARCHAR DEFAULT '',
      harga INT DEFAULT 0,
      cabang VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableDiskon = '''
    CREATE TABLE IF NOT EXISTS tb_diskon (
      poindari INT DEFAULT 0,
      poinsampai INT DEFAULT 0,
      diskon FLOAT DEFAULT 0.0,
      mulai VARCHAR DEFAULT '',
      akhir VARCHAR DEFAULT '',
      is_doublepoin INT DEFAULT 0
    )
  ''';

  static const String _createTableBankCust = '''
    CREATE TABLE IF NOT EXISTS tb_bank_cust (
      nama VARCHAR NOT NULL DEFAULT ''
    )
  ''';

  static const String _createTableBankJual = '''
    CREATE TABLE IF NOT EXISTS tb_bank_jual (
      nama VARCHAR NOT NULL DEFAULT '',
      jenis VARCHAR NOT NULL DEFAULT '',
      norek VARCHAR NOT NULL DEFAULT ''
    )
  ''';

  static const String _createTableKota = '''
    CREATE TABLE IF NOT EXISTS tb_kota (
      kdkota VARCHAR NOT NULL DEFAULT '',
      kota VARCHAR NOT NULL DEFAULT ''
    )
  ''';

  static const String _createTableHistoriJualprod = '''
    CREATE TABLE IF NOT EXISTS tb_histori_jualprod (
      idcust VARCHAR NOT NULL DEFAULT '',
      idprod VARCHAR DEFAULT '',
      ratamaks INT DEFAULT 0
    )
  ''';

  static const String _createTablePromoPoin = '''
    CREATE TABLE IF NOT EXISTS tb_promo_poin (
      tanggal VARCHAR NOT NULL DEFAULT '',
      idcust VARCHAR NOT NULL DEFAULT '',
      produk VARCHAR DEFAULT '',
      poin INT DEFAULT 0,
      satuan INT DEFAULT 0,
      tgl_mulai VARCHAR DEFAULT '',
      tgl_akhir VARCHAR DEFAULT '',
      sisapromopoin INT DEFAULT 0
    )
  ''';

  static const String _createTableSetting = '''
    CREATE TABLE IF NOT EXISTS tb_setting (
      kode VARCHAR NOT NULL DEFAULT '',
      nilai VARCHAR DEFAULT ''
    )
  ''';

  // ── Sales Order ─────────────────────────────────────────────────

  static const String _createTableOrder = '''
    CREATE TABLE IF NOT EXISTS tb_order (
      tgl VARCHAR NOT NULL,
      nonota VARCHAR NOT NULL,
      kelilingan VARCHAR NOT NULL,
      id_cust VARCHAR NOT NULL,
      daerah VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      totalTransaksi INT DEFAULT 0,
      totalBayar INT DEFAULT 0,
      caraBayar VARCHAR DEFAULT '0',
      diskon VARCHAR DEFAULT '0',
      waktu_awal VARCHAR DEFAULT '',
      waktu_akhir VARCHAR DEFAULT '',
      custSaldo VARCHAR DEFAULT '0',
      buktiBayar VARCHAR DEFAULT ' ',
      custBank VARCHAR DEFAULT ' ',
      keterangan VARCHAR DEFAULT ' ',
      statusSync VARCHAR DEFAULT '0',
      lokasi VARCHAR DEFAULT '',
      jmlCetak INT DEFAULT 0,
      statusPrintSOS VARCHAR DEFAULT '0',
      tglKirim VARCHAR DEFAULT '',
      delnote VARCHAR DEFAULT '',
      totalpoin INT DEFAULT 0,
      bruto INT DEFAULT 0,
      prsdisklain INT DEFAULT 0,
      bayarbank INT DEFAULT 0,
      bayartransfer INT DEFAULT 0,
      bayartunai INT DEFAULT 0,
      banknorek VARCHAR DEFAULT '',
      batalkunjung VARCHAR DEFAULT '',
      bataltelp VARCHAR DEFAULT '',
      alasan_batalkunjung VARCHAR DEFAULT '',
      alasan_bataltelp VARCHAR DEFAULT '',
      statAktif VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT '',
      nonota_selisih VARCHAR DEFAULT '',
      statPromoPoin VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableOrderDetail = '''
    CREATE TABLE IF NOT EXISTS tb_order_detail (
      nonota VARCHAR NOT NULL DEFAULT '',
      produk VARCHAR DEFAULT '',
      qty INT DEFAULT 0,
      pcs INT DEFAULT 0,
      harga INT DEFAULT 0,
      jumlah INT DEFAULT 0,
      poin INT DEFAULT 0,
      waktu VARCHAR DEFAULT '0',
      printSOS VARCHAR DEFAULT '0',
      status VARCHAR DEFAULT '0',
      tanggal VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      statSync VARCHAR DEFAULT '',
      id_cust VARCHAR DEFAULT '',
      diskon VARCHAR DEFAULT '',
      statPromoPoin VARCHAR DEFAULT '',
      pointotal INT DEFAULT 0,
      poinplus INT DEFAULT 0,
      bsqty INT DEFAULT 0,
      bspcs INT DEFAULT 0,
      bssebab VARCHAR DEFAULT '',
      bssebabket VARCHAR DEFAULT '',
      bskodeprod VARCHAR DEFAULT '',
      bsexpdate VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT ''
    )
  ''';

  // ── Header / Detail (Nota) ──────────────────────────────────────

  static const String _createTableHeader = '''
    CREATE TABLE IF NOT EXISTS tb_header (
      tgl VARCHAR NOT NULL,
      nonota VARCHAR NOT NULL,
      kelilingan VARCHAR NOT NULL,
      id_cust VARCHAR NOT NULL,
      daerah VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      totalTransaksi INT DEFAULT 0,
      totalBayar INT DEFAULT 0,
      caraBayar VARCHAR DEFAULT '0',
      diskon VARCHAR DEFAULT '0',
      waktu_awal VARCHAR DEFAULT '',
      waktu_akhir VARCHAR DEFAULT '',
      custSaldo VARCHAR DEFAULT '0',
      buktiBayar VARCHAR DEFAULT ' ',
      custBank VARCHAR DEFAULT ' ',
      keterangan VARCHAR DEFAULT ' ',
      statusSync VARCHAR DEFAULT '0',
      lokasi VARCHAR DEFAULT '',
      jmlCetak INT DEFAULT 0,
      statusPrintSOS VARCHAR DEFAULT '0',
      noso VARCHAR DEFAULT '',
      delnote VARCHAR DEFAULT '',
      prsdisklain INT DEFAULT 0,
      bayarbank INT DEFAULT 0,
      bayartransfer INT DEFAULT 0,
      bayartunai INT DEFAULT 0,
      banknorek VARCHAR DEFAULT '',
      totalpoin INT DEFAULT 0,
      bruto INT DEFAULT 0,
      statAktif VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      apk_versi VARCHAR DEFAULT '',
      notes_sales VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT '',
      statRead VARCHAR DEFAULT '',
      statTagihan VARCHAR DEFAULT '',
      statPromoPoin VARCHAR DEFAULT '',
      totalBayar2 INT DEFAULT 0,
      caraBayar2 VARCHAR DEFAULT '',
      banknorek2 VARCHAR DEFAULT '',
      bayarbank2 INT DEFAULT 0,
      custBank2 VARCHAR DEFAULT '',
      bayartransfer2 INT DEFAULT 0,
      buktiBayar2 VARCHAR DEFAULT '',
      bayartunai2 INT DEFAULT 0
    )
  ''';

  static const String _createTableDetail = '''
    CREATE TABLE IF NOT EXISTS tb_detail (
      nonota VARCHAR NOT NULL DEFAULT '',
      produk VARCHAR DEFAULT '',
      qty INT DEFAULT 0,
      pcs INT DEFAULT 0,
      harga INT DEFAULT 0,
      jumlah INT DEFAULT 0,
      poin INT DEFAULT 0,
      waktu VARCHAR DEFAULT '0',
      printSOS VARCHAR DEFAULT '0',
      status VARCHAR DEFAULT '0',
      tanggal VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      statSync VARCHAR DEFAULT '',
      id_cust VARCHAR DEFAULT '',
      nokend VARCHAR DEFAULT '',
      diskon VARCHAR DEFAULT '',
      nobs VARCHAR DEFAULT '',
      statPromoPoin VARCHAR DEFAULT '',
      batalnota VARCHAR DEFAULT '',
      pointotal INT DEFAULT 0,
      poinplus INT DEFAULT 0,
      cabang VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableSalesRekap = '''
    CREATE TABLE IF NOT EXISTS tb_sales_rekap (
      tanggal VARCHAR DEFAULT '',
      nokend1 VARCHAR DEFAULT '',
      nokend2 VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT '',
      liter1 FLOAT DEFAULT 0.00,
      liter2 FLOAT DEFAULT 0.00,
      cara_bayar1 VARCHAR DEFAULT '',
      cara_bayar2 VARCHAR DEFAULT '',
      harga_bbm1 INT DEFAULT 0,
      harga_bbm2 INT DEFAULT 0,
      waktu VARCHAR DEFAULT ''
    )
  ''';

  // ── Calc (Calculator) ───────────────────────────────────────────

  static const String _createTableCalc = '''
    CREATE TABLE IF NOT EXISTS tb_calc (
      tgl VARCHAR NOT NULL,
      nonota VARCHAR NOT NULL,
      kelilingan VARCHAR NOT NULL,
      id_cust VARCHAR NOT NULL,
      daerah VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      totalTransaksi INT DEFAULT 0,
      totalBayar INT DEFAULT 0,
      caraBayar VARCHAR DEFAULT '0',
      diskon VARCHAR DEFAULT '0',
      waktu_awal VARCHAR DEFAULT '',
      waktu_akhir VARCHAR DEFAULT '',
      custSaldo VARCHAR DEFAULT '0',
      buktiBayar VARCHAR DEFAULT ' ',
      custBank VARCHAR DEFAULT ' ',
      keterangan VARCHAR DEFAULT ' ',
      statusSync VARCHAR DEFAULT '0',
      lokasi VARCHAR DEFAULT '',
      jmlCetak INT DEFAULT 0,
      statusPrintSOS VARCHAR DEFAULT '0',
      tglKirim VARCHAR DEFAULT '',
      delnote VARCHAR DEFAULT '',
      totalpoin INT DEFAULT 0,
      bruto INT DEFAULT 0,
      prsdisklain INT DEFAULT 0,
      bayarbank INT DEFAULT 0,
      bayartransfer INT DEFAULT 0,
      bayartunai INT DEFAULT 0,
      banknorek VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableCalcDetail = '''
    CREATE TABLE IF NOT EXISTS tb_calc_detail (
      nonota VARCHAR NOT NULL DEFAULT '',
      produk VARCHAR DEFAULT '',
      qty INT DEFAULT 0,
      pcs INT DEFAULT 0,
      harga INT DEFAULT 0,
      jumlah INT DEFAULT 0,
      poin INT DEFAULT 0,
      waktu VARCHAR DEFAULT '0',
      printSOS VARCHAR DEFAULT '0',
      status VARCHAR DEFAULT '0'
    )
  ''';

  // ── Sample tables ───────────────────────────────────────────────

  static const String _createTableSampel = '''
    CREATE TABLE IF NOT EXISTS tb_sampel (
      tgl VARCHAR NOT NULL,
      nonota VARCHAR NOT NULL,
      kelilingan VARCHAR NOT NULL,
      id_cust VARCHAR NOT NULL,
      daerah VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      totalTransaksi INT DEFAULT 0,
      totalBayar INT DEFAULT 0,
      caraBayar VARCHAR DEFAULT '0',
      diskon VARCHAR DEFAULT '0',
      waktu_awal VARCHAR DEFAULT '',
      waktu_akhir VARCHAR DEFAULT '',
      custSaldo VARCHAR DEFAULT '0',
      buktiBayar VARCHAR DEFAULT ' ',
      custBank VARCHAR DEFAULT ' ',
      keterangan VARCHAR DEFAULT ' ',
      statusSync VARCHAR DEFAULT '0',
      lokasi VARCHAR DEFAULT '',
      jmlCetak INT DEFAULT 0,
      statusPrintSOS VARCHAR DEFAULT '0',
      noso VARCHAR DEFAULT '',
      delnote VARCHAR DEFAULT '',
      prsdisklain INT DEFAULT 0,
      bayarbank INT DEFAULT 0,
      bayartransfer INT DEFAULT 0,
      bayartunai INT DEFAULT 0,
      banknorek VARCHAR DEFAULT '',
      totalpoin INT DEFAULT 0,
      bruto INT DEFAULT 0,
      statAktif VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      apk_versi VARCHAR DEFAULT '',
      notes_sales VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT '',
      statRead VARCHAR DEFAULT '',
      statTagihan VARCHAR DEFAULT '',
      statPromoPoin VARCHAR DEFAULT '',
      totalBayar2 INT DEFAULT 0,
      caraBayar2 VARCHAR DEFAULT '',
      banknorek2 VARCHAR DEFAULT '',
      bayarbank2 INT DEFAULT 0,
      custBank2 VARCHAR DEFAULT '',
      bayartransfer2 INT DEFAULT 0,
      buktiBayar2 VARCHAR DEFAULT '',
      bayartunai2 INT DEFAULT 0
    )
  ''';

  static const String _createTableSampelDetail = '''
    CREATE TABLE IF NOT EXISTS tb_sampel_detail (
      nonota VARCHAR NOT NULL DEFAULT '',
      produk VARCHAR DEFAULT '',
      qty INT DEFAULT 0,
      pcs INT DEFAULT 0,
      harga INT DEFAULT 0,
      jumlah INT DEFAULT 0,
      poin INT DEFAULT 0,
      waktu VARCHAR DEFAULT '0',
      printSOS VARCHAR DEFAULT '0',
      status VARCHAR DEFAULT '0',
      tanggal VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      statSync VARCHAR DEFAULT '',
      id_cust VARCHAR DEFAULT '',
      nokend VARCHAR DEFAULT '',
      diskon VARCHAR DEFAULT '',
      nobs VARCHAR DEFAULT '',
      batalnota VARCHAR DEFAULT '',
      sachet VARCHAR DEFAULT '',
      tgl_ajuan VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableSampelKdprod = '''
    CREATE TABLE IF NOT EXISTS tb_sampel_kdprod (
      tgl VARCHAR NOT NULL,
      idcust VARCHAR NOT NULL,
      produk VARCHAR DEFAULT '',
      kategori VARCHAR DEFAULT '',
      exp_date VARCHAR DEFAULT '',
      kode_produksi VARCHAR DEFAULT '',
      dus INT DEFAULT 0,
      pcs INT DEFAULT 0,
      nokend1 VARCHAR DEFAULT '',
      nokend2 VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      nonota VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableConfirmSampel = '''
    CREATE TABLE IF NOT EXISTS tb_confirm_sampel (
      tanggal VARCHAR NOT NULL DEFAULT '',
      idprod VARCHAR NOT NULL DEFAULT '',
      dus INT DEFAULT 0,
      pcs INT DEFAULT 0
    )
  ''';

  // ── Marketing Sample tables ──────────────────────────────────────

  static const String _createTableSampelMarketing = '''
    CREATE TABLE IF NOT EXISTS tb_sampel_marketing (
      tanggal VARCHAR NOT NULL DEFAULT '',
      nonota VARCHAR NOT NULL DEFAULT '',
      idcust VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      cabang VARCHAR DEFAULT '',
      status VARCHAR DEFAULT 'pending',
      created_at VARCHAR DEFAULT '',
      statsync VARCHAR DEFAULT '0'
    )
  ''';

  static const String _createTableSampelMarketingDetail = '''
    CREATE TABLE IF NOT EXISTS tb_sampel_marketing_detail (
      nonota VARCHAR NOT NULL DEFAULT '',
      idprod VARCHAR DEFAULT '',
      nama_produk VARCHAR DEFAULT '',
      dus INT DEFAULT 0,
      pcs INT DEFAULT 0
    )
  ''';

  // ── Attendance table ────────────────────────────────────────────

  static const String _createTableAbsen = '''
    CREATE TABLE IF NOT EXISTS tb_absen (
      tanggal VARCHAR NOT NULL DEFAULT '',
      waktu VARCHAR DEFAULT '',
      nokend VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      lokasi VARCHAR DEFAULT '',
      altitude VARCHAR DEFAULT '',
      kecepatan VARCHAR DEFAULT '',
      akurasi VARCHAR DEFAULT '',
      stat_mock VARCHAR DEFAULT '',
      stat_root VARCHAR DEFAULT '',
      status_sync VARCHAR DEFAULT '0'
    )
  ''';

  // ── Operational tables ──────────────────────────────────────────

  static const String _createTableLogs = '''
    CREATE TABLE IF NOT EXISTS tb_logs (
      tanggal VARCHAR DEFAULT '',
      nokend VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      lokasi VARCHAR DEFAULT '',
      altitude VARCHAR DEFAULT '',
      kecepatan VARCHAR DEFAULT '',
      akurasi VARCHAR DEFAULT '',
      rotasi VARCHAR DEFAULT '',
      stat_mock VARCHAR DEFAULT '',
      stat_root VARCHAR DEFAULT '',
      id_cust VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableBayarTagihan = '''
    CREATE TABLE IF NOT EXISTS tb_bayar_tagihan (
      tglbayar VARCHAR NOT NULL DEFAULT '',
      nokend VARCHAR DEFAULT '',
      tglnota INT DEFAULT 0,
      nonota INT DEFAULT 0,
      idcust INT DEFAULT 0,
      jmlbayar INT DEFAULT 0,
      cabang INT DEFAULT 0,
      idcustcab VARCHAR DEFAULT '0',
      bayar_tunai VARCHAR DEFAULT '0',
      bayar_bank VARCHAR DEFAULT '0',
      bayar_transfer VARCHAR DEFAULT '',
      banknorek VARCHAR DEFAULT '',
      nobuktibayar VARCHAR DEFAULT '',
      custbank VARCHAR DEFAULT '',
      statSync VARCHAR DEFAULT '',
      waktu VARCHAR DEFAULT '',
      kel VARCHAR DEFAULT '',
      idtagihan VARCHAR DEFAULT '',
      jmlcetak INT DEFAULT 0
    )
  ''';

  static const String _createTableTagihan = '''
    CREATE TABLE IF NOT EXISTS tb_tagihan (
      tglnota VARCHAR NOT NULL DEFAULT '',
      nonota VARCHAR NOT NULL DEFAULT '',
      idcust VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      jml_tagihan INT DEFAULT 0,
      jml_bayar INT DEFAULT 0,
      sisa INT DEFAULT 0,
      cabang VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTablePkb = '''
    CREATE TABLE IF NOT EXISTS tb_pkb (
      nopkb VARCHAR NOT NULL DEFAULT '',
      tanggal VARCHAR NOT NULL DEFAULT '',
      idcust VARCHAR DEFAULT '',
      nama VARCHAR DEFAULT '',
      ktp VARCHAR DEFAULT '',
      npwp VARCHAR DEFAULT '',
      alamatusaha VARCHAR DEFAULT '',
      alamatrumah VARCHAR DEFAULT '',
      rtrumah VARCHAR DEFAULT '',
      rwrumah VARCHAR DEFAULT '',
      desarumah VARCHAR DEFAULT '',
      camatrumah VARCHAR DEFAULT '',
      kabkodyarumah VARCHAR DEFAULT '',
      daerah VARCHAR DEFAULT '',
      telp1 VARCHAR DEFAULT '',
      telp2 VARCHAR DEFAULT '',
      carabayar VARCHAR DEFAULT '',
      statcust VARCHAR DEFAULT '',
      salespkb VARCHAR DEFAULT '',
      tmptelp VARCHAR DEFAULT '',
      wkttmptelp VARCHAR DEFAULT '',
      salestmptelp VARCHAR DEFAULT '',
      statsync VARCHAR DEFAULT '',
      namatoko VARCHAR DEFAULT '',
      koordinat VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableDenominasi = '''
    CREATE TABLE IF NOT EXISTS tb_denominasi (
      tanggal VARCHAR NOT NULL DEFAULT '',
      nokend VARCHAR NOT NULL DEFAULT '',
      sales VARCHAR NOT NULL DEFAULT '',
      nota INT NOT NULL DEFAULT 0,
      created_at VARCHAR NOT NULL DEFAULT '',
      printed_at VARCHAR NOT NULL DEFAULT '',
      jenis VARCHAR DEFAULT '',
      nominal INT DEFAULT 0,
      jumlah INT DEFAULT 0,
      total INT DEFAULT 0
    )
  ''';

  static const String _createTableBiayaRider = '''
    CREATE TABLE IF NOT EXISTS tb_biaya_rider (
      tanggal VARCHAR NOT NULL DEFAULT '',
      nokend VARCHAR NOT NULL DEFAULT '',
      sales VARCHAR NOT NULL DEFAULT '',
      idbiaya VARCHAR NOT NULL DEFAULT '',
      created_at VARCHAR NOT NULL DEFAULT '',
      total INT DEFAULT 0,
      kunci_at VARCHAR NOT NULL DEFAULT ''
    )
  ''';

  static const String _createTableBiayaRiderRinci = '''
    CREATE TABLE IF NOT EXISTS tb_biaya_rider_rinci (
      tanggal VARCHAR NOT NULL DEFAULT '',
      nokend VARCHAR NOT NULL DEFAULT '',
      sales VARCHAR NOT NULL DEFAULT '',
      idbiaya VARCHAR NOT NULL DEFAULT '',
      created_at VARCHAR NOT NULL DEFAULT '',
      jenis VARCHAR DEFAULT '',
      catatan VARCHAR DEFAULT '',
      cbayar VARCHAR DEFAULT '',
      nominal INT DEFAULT 0
    )
  ''';

  static const String _createTableKodeProduksi = '''
    CREATE TABLE IF NOT EXISTS tb_kodeProduksi (
      tgl VARCHAR NOT NULL,
      idcust VARCHAR NOT NULL,
      produk VARCHAR DEFAULT '',
      kategori VARCHAR DEFAULT '',
      exp_date VARCHAR DEFAULT '',
      kode_produksi VARCHAR DEFAULT '',
      dus INT DEFAULT 0,
      pcs INT DEFAULT 0,
      nokend1 VARCHAR DEFAULT '',
      nokend2 VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      nonota VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableUbahkunjung = '''
    CREATE TABLE IF NOT EXISTS tb_ubahkunjung (
      tanggal VARCHAR DEFAULT '',
      nokend VARCHAR DEFAULT '',
      nopkh VARCHAR DEFAULT '',
      keterangan VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      cetakjam VARCHAR DEFAULT '',
      statsync VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableUbahkunjungDetail = '''
    CREATE TABLE IF NOT EXISTS tb_ubahkunjung_detail (
      tanggal VARCHAR DEFAULT '',
      nopkh VARCHAR DEFAULT '',
      idcust VARCHAR DEFAULT '',
      nonota VARCHAR DEFAULT '',
      idprod VARCHAR DEFAULT '',
      isipeti INT DEFAULT 0,
      isisatu INT DEFAULT 0,
      turunpeti INT DEFAULT 0,
      turunsatu INT DEFAULT 0,
      bayarpeti INT DEFAULT 0,
      bayarsatu INT DEFAULT 0,
      nominal INT DEFAULT 0,
      bayarnominal INT DEFAULT 0,
      jenis VARCHAR DEFAULT '',
      isjadwal INT DEFAULT 0,
      statsync VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableSelisih = '''
    CREATE TABLE IF NOT EXISTS tb_selisih (
      tanggal VARCHAR DEFAULT '',
      noso VARCHAR DEFAULT '',
      idcust VARCHAR DEFAULT '',
      nonota VARCHAR DEFAULT '',
      idprod VARCHAR DEFAULT '',
      isipeti INT DEFAULT 0,
      isisatu INT DEFAULT 0,
      turunpeti INT DEFAULT 0,
      turunsatu INT DEFAULT 0,
      nominal INT DEFAULT 0,
      jenis VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      statsync VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTableHadiah = '''
    CREATE TABLE IF NOT EXISTS tb_hadiah (
      tanggal VARCHAR DEFAULT '',
      idcust VARCHAR DEFAULT '',
      customer VARCHAR DEFAULT '',
      sales VARCHAR DEFAULT '',
      item VARCHAR DEFAULT '',
      qty INT DEFAULT 0,
      status_sync VARCHAR DEFAULT '0'
    )
  ''';

  // ── Native feature gap tables (v2) ──────────────────────────────

  static const String _createTableKunciHarga = '''
    CREATE TABLE IF NOT EXISTS tb_kunci_harga (
      id_cust VARCHAR NOT NULL DEFAULT '',
      idprod VARCHAR NOT NULL DEFAULT '',
      harga_kunci INT DEFAULT 0,
      last_sync VARCHAR DEFAULT '',
      PRIMARY KEY (id_cust, idprod)
    )
  ''';

  static const String _createTableLembarKelilingan = '''
    CREATE TABLE IF NOT EXISTS tb_lembar_kelilingan (
      tanggal VARCHAR NOT NULL DEFAULT '',
      nokend VARCHAR NOT NULL DEFAULT '',
      idprod VARCHAR DEFAULT '',
      id_cust VARCHAR DEFAULT '',
      kategori VARCHAR DEFAULT '',
      qty INT DEFAULT 0,
      pcs INT DEFAULT 0,
      nonota VARCHAR DEFAULT '',
      matched INT DEFAULT 0,
      last_sync VARCHAR DEFAULT ''
    )
  ''';

  static const String _createTablePromoHargaTrack = '''
    CREATE TABLE IF NOT EXISTS tb_promo_harga_track (
      tanggal VARCHAR NOT NULL DEFAULT '',
      id_cust VARCHAR NOT NULL DEFAULT '',
      idprod VARCHAR NOT NULL DEFAULT '',
      kelilingan VARCHAR NOT NULL DEFAULT '',
      promo_qty INT DEFAULT 0,
      nonota VARCHAR DEFAULT '',
      last_sync VARCHAR DEFAULT ''
    )
  ''';

  // ═══════════════════════════════════════════════════════════════
  // CONVENIENCE METHODS
  // ═══════════════════════════════════════════════════════════════

  /// Get or create a setting value (mirrors SettingTable.java)
  Future<String> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'tb_setting',
      columns: ['nilai'],
      where: 'kode = ?',
      whereArgs: [key],
    );
    if (result.isEmpty) return '';
    return result.first['nilai']?.toString() ?? '';
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    final existing = await db.query(
      'tb_setting',
      where: 'kode = ?',
      whereArgs: [key],
    );
    if (existing.isEmpty) {
      await db.insert('tb_setting', {'kode': key, 'nilai': value});
    } else {
      await db.update(
        'tb_setting',
        {'nilai': value},
        where: 'kode = ?',
        whereArgs: [key],
      );
    }
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
