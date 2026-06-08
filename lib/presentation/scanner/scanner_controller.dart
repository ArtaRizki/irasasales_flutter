import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/local/database_helper.dart';
import '../../data/models/models.dart';

/// Controller for the Scanner module.
///
/// Opens device camera with barcode detection overlay using mobile_scanner,
/// supports Code128, EAN-13, and QR code formats. Decodes barcode value
/// and returns it to the calling module. Handles camera unavailability,
/// permission denied, barcode not found, and manual dismiss.
///
/// Requirements: 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7
class ScannerController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // ── Observable state ─────────────────────────────────────────────
  var scannedValue = ''.obs;
  var isScanning = false.obs;
  var errorMessage = ''.obs;

  /// The mobile_scanner controller for camera management.
  late MobileScannerController cameraController;

  @override
  void onInit() {
    super.onInit();
    _initCamera();
  }

  @override
  void onClose() {
    cameraController.dispose();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════════

  /// Initialize camera with barcode detection.
  ///
  /// Requirement 14.1: Open device camera with barcode detection overlay
  /// within 3 seconds.
  /// Requirement 14.3: Support Code128, EAN-13, QR code formats.
  void _initCamera() {
    cameraController = MobileScannerController(
      formats: [
        BarcodeFormat.code128,
        BarcodeFormat.ean13,
        BarcodeFormat.qrCode,
      ],
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      detectionTimeoutMs: 3000,
    );
    isScanning.value = true;
    errorMessage.value = '';
  }

  // ═══════════════════════════════════════════════════════════════
  // BARCODE DETECTION
  // ═══════════════════════════════════════════════════════════════

  /// Handles a detected barcode from the camera feed.
  ///
  /// Requirement 14.2: Decode barcode value and return to calling module.
  /// Requirement 14.5: Close camera view and pass decoded value to
  /// the requesting screen.
  void onBarcodeDetected(String value) {
    if (!isScanning.value) return;
    if (value.isEmpty) return;

    isScanning.value = false;
    scannedValue.value = value;

    // Return result to calling module via Get.back
    Get.back(result: value);
  }

  // ═══════════════════════════════════════════════════════════════
  // PRODUCT LOOKUP
  // ═══════════════════════════════════════════════════════════════

  /// Looks up a barcode value against the local product database (tb_produk).
  ///
  /// Requirement 14.7: If decoded barcode does not match any product,
  /// display "not found" message and allow re-scan or dismiss.
  ///
  /// Returns the matching [ProdukModel] or null if not found.
  Future<ProdukModel?> lookupProduct(String barcode) async {
    if (barcode.isEmpty) return null;

    try {
      final db = await _dbHelper.database;
      final results = await db.query(
        'tb_produk',
        where: 'idprod = ?',
        whereArgs: [barcode.trim()],
        limit: 1,
      );

      if (results.isNotEmpty) {
        return ProdukModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      Get.log('Error looking up product by barcode: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // CAMERA ERROR HANDLING
  // ═══════════════════════════════════════════════════════════════

  /// Handles camera errors (unavailable or permission denied).
  ///
  /// Requirement 14.4: If camera is unavailable or permission denied,
  /// display error message and close scanner view.
  void onCameraError(String error) {
    isScanning.value = false;
    errorMessage.value = error;
  }

  // ═══════════════════════════════════════════════════════════════
  // NOT FOUND HANDLING
  // ═══════════════════════════════════════════════════════════════

  /// Handles barcode not matching any product. Allows re-scan.
  ///
  /// Requirement 14.7: Display "not found" message, allow re-scan or dismiss.
  void onProductNotFound() {
    errorMessage.value = 'Produk tidak ditemukan';
    scannedValue.value = '';
    isScanning.value = true;
  }

  /// Resets state to allow another scan attempt.
  void rescan() {
    scannedValue.value = '';
    errorMessage.value = '';
    isScanning.value = true;
  }

  // ═══════════════════════════════════════════════════════════════
  // DISMISS
  // ═══════════════════════════════════════════════════════════════

  /// Dismisses the scanner without returning a value.
  ///
  /// Requirement 14.6: Close camera view and return to requesting screen
  /// without a value.
  void dismiss() {
    isScanning.value = false;
    Get.back(result: null);
  }
}
