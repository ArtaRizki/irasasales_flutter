import 'package:get/get.dart';

import '../data/local/database_helper.dart';
import '../data/models/selisih_detail.dart';
import '../data/models/selisih_entry.dart';
import '../data/providers/api_provider.dart';
import 'crash_reporter.dart';

/// Manages goods discrepancy (selisih) tracking between loaded and delivered
/// quantities. Provides correction order creation with duplicate prevention
/// and cancellation with state restoration.
///
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7
class SelisihManager extends GetxService {
  late final ApiProvider _api;
  late final DatabaseHelper _db;
  late final CrashReporter _crashReporter;

  @override
  void onInit() {
    super.onInit();
    _api = Get.find<ApiProvider>();
    _db = Get.find<DatabaseHelper>();
    _crashReporter = Get.find<CrashReporter>();
  }

  /// Calculates discrepancy: iPcsisi - iPcsturun.
  ///
  /// Requirement: 7.1
  int calculateSelisih(int iPcsisi, int iPcsturun) {
    return iPcsisi - iPcsturun;
  }

  /// Returns all products with non-zero discrepancy for the given date and vehicle.
  ///
  /// Queries tb_selisih for entries where the loaded vs. delivered quantities
  /// differ. If no local selisih data is found, falls back to computing from
  /// lembar kelilingan data.
  ///
  /// Requirement: 7.2
  Future<List<SelisihEntry>> getDiscrepancies(
      String tanggal, String noKendaraan) async {
    final db = await _db.database;

    // First try to get from the tb_selisih table filtered by date
    final rows = await db.query(
      'tb_selisih',
      where: 'tanggal = ?',
      whereArgs: [tanggal],
    );

    if (rows.isNotEmpty) {
      return rows
          .map((row) => _selisihEntryFromDbRow(row))
          .where((entry) => entry.iSelisih != 0)
          .toList();
    }

    // Fallback: compute from lembar kelilingan data (Req 7.7)
    return _computeFromLembarKelilingan(tanggal, noKendaraan);
  }

  /// Creates a correction order linked via sNonotaSelisih to the original nota.
  ///
  /// Returns true if the correction order was successfully created, false if
  /// a duplicate already exists (Req 7.6) or on failure.
  ///
  /// Requirement: 7.3, 7.6
  Future<bool> createCorrectionOrder(
      String originalNonota, String productId) async {
    // Prevent duplicates (Req 7.6)
    final alreadyExists = await hasCorrectionOrder(originalNonota, productId);
    if (alreadyExists) {
      return false;
    }

    final db = await _db.database;

    try {
      // Generate correction nota number linked to original
      final correctionNonota = '${originalNonota}_SEL';

      // Update the original order to link the correction via nonota_selisih
      await db.update(
        'tb_order',
        {'nonota_selisih': correctionNonota},
        where: 'nonota = ? AND EXISTS (SELECT 1 FROM tb_order_detail WHERE nonota = ? AND produk = ?)',
        whereArgs: [originalNonota, originalNonota, productId],
      );

      // Also try tb_header for nota-based records
      await db.update(
        'tb_header',
        {'nonota_selisih': correctionNonota},
        where: 'nonota = ?',
        whereArgs: [originalNonota],
      );

      return true;
    } catch (e) {
      _crashReporter.recordError(e, StackTrace.current);
      return false;
    }
  }

  /// Checks whether a correction order already exists for the given
  /// (originalNonota, productId) combination.
  ///
  /// Requirement: 7.6
  Future<bool> hasCorrectionOrder(
      String originalNonota, String productId) async {
    final db = await _db.database;

    // Check if a nonota_selisih link already exists in tb_order
    final orderRows = await db.query(
      'tb_order',
      columns: ['nonota_selisih'],
      where:
          'nonota = ? AND nonota_selisih IS NOT NULL AND nonota_selisih != \'\'',
      whereArgs: [originalNonota],
      limit: 1,
    );

    if (orderRows.isNotEmpty) {
      // Verify the correction is for the same product
      final corrNonota = orderRows.first['nonota_selisih']?.toString() ?? '';
      if (corrNonota.isNotEmpty) {
        final detailRows = await db.query(
          'tb_order_detail',
          where: 'nonota = ? AND produk = ?',
          whereArgs: [originalNonota, productId],
          limit: 1,
        );
        if (detailRows.isNotEmpty) return true;
      }
    }

    // Also check tb_header for nota-based records
    final headerRows = await db.query(
      'tb_header',
      columns: ['nonota_selisih'],
      where:
          'nonota = ? AND nonota_selisih IS NOT NULL AND nonota_selisih != \'\'',
      whereArgs: [originalNonota],
      limit: 1,
    );

    if (headerRows.isNotEmpty) {
      return true;
    }

    return false;
  }

  /// Fetches detail for a specific product from the ambilBarangTurunDetail API.
  /// Falls back to locally calculated values from LembarKelilinganTable on failure.
  ///
  /// Requirement: 7.4, 7.7
  Future<SelisihDetail?> fetchDetail(
      String productId, String noKendaraan) async {
    try {
      final apiResult = await _api.ambilBarangTurunDetail(productId, noKendaraan);
      if (apiResult != null) {
        return SelisihDetail.fromMap(apiResult);
      }
    } catch (e) {
      _crashReporter.recordError(e, StackTrace.current);
    }

    // Fallback: compute from local lembar kelilingan data (Req 7.7)
    return _computeDetailFromLocal(productId, noKendaraan);
  }

  /// Handles cancellation of a correction order: clears selisih entries
  /// associated with that correction and restores original discrepancy state.
  ///
  /// Requirement: 7.5
  Future<void> cancelCorrectionOrder(String correctionNonota) async {
    final db = await _db.database;

    try {
      // Find the original nota that links to this correction
      final orderRows = await db.query(
        'tb_order',
        columns: ['nonota'],
        where: 'nonota_selisih = ?',
        whereArgs: [correctionNonota],
      );

      // Clear the nonota_selisih linkage in tb_order
      await db.update(
        'tb_order',
        {'nonota_selisih': ''},
        where: 'nonota_selisih = ?',
        whereArgs: [correctionNonota],
      );

      // Clear the nonota_selisih linkage in tb_header
      await db.update(
        'tb_header',
        {'nonota_selisih': ''},
        where: 'nonota_selisih = ?',
        whereArgs: [correctionNonota],
      );

      // Remove selisih entries associated with the correction order
      if (orderRows.isNotEmpty) {
        final originalNonota = orderRows.first['nonota']?.toString() ?? '';
        if (originalNonota.isNotEmpty) {
          await db.delete(
            'tb_selisih',
            where: 'nonota = ?',
            whereArgs: [correctionNonota],
          );
        }
      }
    } catch (e) {
      _crashReporter.recordError(e, StackTrace.current);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Converts a tb_selisih database row to a SelisihEntry.
  SelisihEntry _selisihEntryFromDbRow(Map<String, dynamic> row) {
    final iPcsisi = _parseInt(row['isipeti']) + _parseInt(row['isisatu']);
    final iPcsturun = _parseInt(row['turunpeti']) + _parseInt(row['turunsatu']);
    return SelisihEntry(
      productId: row['idprod']?.toString() ?? '',
      productName: '', // tb_selisih doesn't store name; consumer can look up
      iPcsisi: iPcsisi,
      iPcsturun: iPcsturun,
      iSelisih: iPcsisi - iPcsturun,
      nonotaSelisih: row['nonota']?.toString(),
    );
  }

  /// Computes discrepancies from lembar kelilingan data as a local fallback.
  Future<List<SelisihEntry>> _computeFromLembarKelilingan(
      String tanggal, String noKendaraan) async {
    final db = await _db.database;

    // Aggregate qty loaded vs qty dropped per product from lembar kelilingan
    final rows = await db.rawQuery('''
      SELECT idprod,
             SUM(CASE WHEN kategori = 'bs_turun' THEN qty ELSE 0 END) as total_turun,
             SUM(CASE WHEN kategori != 'bs_turun' THEN qty ELSE 0 END) as total_isi
      FROM tb_lembar_kelilingan
      WHERE tanggal = ? AND nokend = ?
      GROUP BY idprod
    ''', [tanggal, noKendaraan]);

    final entries = <SelisihEntry>[];
    for (final row in rows) {
      final isi = _parseInt(row['total_isi']);
      final turun = _parseInt(row['total_turun']);
      final selisih = isi - turun;
      if (selisih != 0) {
        entries.add(SelisihEntry(
          productId: row['idprod']?.toString() ?? '',
          productName: '',
          iPcsisi: isi,
          iPcsturun: turun,
          iSelisih: selisih,
        ));
      }
    }
    return entries;
  }

  /// Computes detail for a single product from local lembar kelilingan data.
  Future<SelisihDetail?> _computeDetailFromLocal(
      String productId, String noKendaraan) async {
    final db = await _db.database;

    final rows = await db.rawQuery('''
      SELECT idprod, tanggal,
             SUM(CASE WHEN kategori = 'bs_turun' THEN qty ELSE 0 END) as total_turun,
             SUM(CASE WHEN kategori != 'bs_turun' THEN qty ELSE 0 END) as total_isi
      FROM tb_lembar_kelilingan
      WHERE idprod = ? AND nokend = ?
      GROUP BY idprod
    ''', [productId, noKendaraan]);

    if (rows.isEmpty) return null;

    final row = rows.first;
    final isi = _parseInt(row['total_isi']);
    final turun = _parseInt(row['total_turun']);

    // Optionally look up product name from tb_produk
    String productName = '';
    final prodRows = await db.query(
      'tb_produk',
      columns: ['nama'],
      where: 'idprod = ?',
      whereArgs: [productId],
      limit: 1,
    );
    if (prodRows.isNotEmpty) {
      productName = prodRows.first['nama']?.toString() ?? '';
    }

    return SelisihDetail(
      productId: productId,
      productName: productName,
      iPcsisi: isi,
      iPcsturun: turun,
      iSelisih: isi - turun,
      noKendaraan: noKendaraan,
      tanggal: row['tanggal']?.toString() ?? '',
    );
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString().trim()) ?? 0;
  }
}
