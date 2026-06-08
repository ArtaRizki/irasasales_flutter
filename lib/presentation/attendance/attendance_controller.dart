import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/database_helper.dart';
import '../../services/location_service.dart';
import '../../services/root_detector.dart';

/// Controller for the Attendance module.
///
/// Handles location capture via [LocationService], displays current date/time
/// and GPS coordinates, and submits attendance records to the local database.
///
/// Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6
class AttendanceController extends GetxController {
  // ── Observable state ───────────────────────────────────────────────────────
  var currentDate = ''.obs;
  var currentTime = ''.obs;
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var altitude = 0.0.obs;
  var speed = 0.0.obs;
  var accuracy = 0.0.obs;
  var isMockLocation = false.obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var isLocationCaptured = false.obs;
  var isSubmitted = false.obs;

  // ── Timer for live clock update ────────────────────────────────────────────
  Timer? _clockTimer;

  // ── Services ───────────────────────────────────────────────────────────────
  late final LocationService _locationService;
  late final RootDetector _rootDetector;

  @override
  void onInit() {
    super.onInit();
    _locationService = Get.find<LocationService>();
    _rootDetector = Get.find<RootDetector>();

    // Auto-capture date and time on init
    _updateDateTime();
    _startClock();

    // Auto-capture location on module load
    captureLocation();
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    super.onClose();
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Captures the current GPS position via LocationService with a 30-second timeout.
  ///
  /// On success, updates latitude, longitude, altitude, speed, accuracy, and
  /// mock-location flag observables. On timeout or error, sets an error message
  /// and prevents submission.
  Future<void> captureLocation() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final locationData = await _locationService.getCurrentLocation(
        timeoutSeconds: 30,
      );

      latitude.value = (locationData['latitude'] as num?)?.toDouble() ?? 0.0;
      longitude.value = (locationData['longitude'] as num?)?.toDouble() ?? 0.0;
      altitude.value = (locationData['altitude'] as num?)?.toDouble() ?? 0.0;
      speed.value = (locationData['speed'] as num?)?.toDouble() ?? 0.0;
      accuracy.value = (locationData['accuracy'] as num?)?.toDouble() ?? 0.0;
      isMockLocation.value = locationData['isMockLocation'] as bool? ?? false;
      isLocationCaptured.value = true;
    } on TimeoutException {
      errorMessage.value =
          'Tidak dapat menentukan lokasi. GPS timeout setelah 30 detik.';
      isLocationCaptured.value = false;
    } catch (e) {
      errorMessage.value =
          'Tidak dapat menentukan lokasi: ${e.toString().replaceAll('Exception: ', '')}';
      isLocationCaptured.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Submits an attendance record to the local database (tb_absen).
  ///
  /// Stores GPS data (latitude, longitude, altitude, speed, accuracy),
  /// mock-location status, root status, date, time, sales name, and vehicle.
  /// Sets statusSync to '0' (pending sync).
  Future<void> submitAttendance() async {
    if (!isLocationCaptured.value) {
      errorMessage.value =
          'Tidak dapat submit absensi. Lokasi GPS belum tersedia.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final db = await DatabaseHelper.instance.database;
      final prefs = await SharedPreferences.getInstance();

      final sales = prefs.getString('sales_name') ?? '';
      final nokend = prefs.getString('nokend') ?? '';
      final now = DateTime.now();
      final tanggal = DateFormat('yyyy-MM-dd').format(now);
      final waktu = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

      await db.insert('tb_absen', {
        'tanggal': tanggal,
        'waktu': waktu,
        'nokend': nokend,
        'sales': sales,
        'lokasi': '${latitude.value},${longitude.value}',
        'altitude': altitude.value.toString(),
        'kecepatan': speed.value.toString(),
        'akurasi': accuracy.value.toString(),
        'stat_mock': isMockLocation.value ? '1' : '0',
        'stat_root': _rootDetector.statusString,
        'status_sync': '0',
      });

      isSubmitted.value = true;
    } catch (e) {
      errorMessage.value = 'Gagal menyimpan absensi: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Updates the observable date and time strings.
  void _updateDateTime() {
    final now = DateTime.now();
    currentDate.value = DateFormat('yyyy-MM-dd').format(now);
    currentTime.value = DateFormat('HH:mm:ss').format(now);
  }

  /// Starts a periodic timer that updates the clock every second.
  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateDateTime();
    });
  }
}
