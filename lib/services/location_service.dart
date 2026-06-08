import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local/database_helper.dart';
import 'root_detector.dart';

/// Infrastructure service for GPS-based location tracking and periodic logging.
///
/// Captures latitude, longitude, altitude, speed, accuracy, rotation (heading),
/// and mock-location flag. Supports periodic background capture at configurable
/// intervals and stores position data to tb_logs via DatabaseHelper.
///
/// Requirements: 22.1, 22.2, 22.3, 22.4, 22.5, 1.3
class LocationService extends GetxService {
  // ── Observable state ───────────────────────────────────────────────────────
  var lastLatitude = 0.0.obs;
  var lastLongitude = 0.0.obs;
  var lastAltitude = 0.0.obs;
  var lastSpeed = 0.0.obs;
  var lastAccuracy = 0.0.obs;
  var lastRotation = 0.0.obs;
  var isMockLocation = false.obs;

  // ── Periodic capture ───────────────────────────────────────────────────────
  Timer? _periodicTimer;

  // ── Timestamp of last successful capture ───────────────────────────────────
  DateTime? _lastCaptureTime;

  // ── Constants ──────────────────────────────────────────────────────────────
  static const int _defaultTimeoutSeconds = 30;
  static const int _recencyCacheSeconds = 120;
  static const int _defaultPeriodicIntervalSeconds = 60;

  /// Initializes the service: checks/requests permissions and determines
  /// initial location state.
  Future<LocationService> init() async {
    await _ensurePermissions();
    return this;
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Captures the current device position with a 30-second timeout.
  ///
  /// Updates all observable fields (latitude, longitude, altitude, speed,
  /// accuracy, rotation, mock-location flag).
  /// Throws [TimeoutException] if GPS acquisition fails within the timeout.
  /// Prompts the user to enable GPS if the location service is disabled.
  Future<void> capturePosition() async {
    // Check if location services are enabled — prompt if not
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Open system location settings dialog
      await Geolocator.openLocationSettings();
      // Re-check after user interaction
      final enabledAfterPrompt = await Geolocator.isLocationServiceEnabled();
      if (!enabledAfterPrompt) {
        throw Exception('GPS is disabled. Please enable location services.');
      }
    }

    await _ensurePermissions();

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: _defaultTimeoutSeconds),
      ),
    );

    _updateFromPosition(position);
    _lastCaptureTime = DateTime.now();
  }

  /// Returns the current location as a map suitable for attaching to records.
  ///
  /// Uses a 120-second recency check: if the last capture is within 120 seconds,
  /// returns cached values. Otherwise performs a fresh GPS acquisition.
  ///
  /// [timeoutSeconds] — GPS acquisition timeout (default: 30 seconds).
  Future<Map<String, dynamic>> getCurrentLocation({
    int timeoutSeconds = _defaultTimeoutSeconds,
  }) async {
    // Check if cached position is recent enough (within 120 seconds)
    if (_lastCaptureTime != null) {
      final elapsed = DateTime.now().difference(_lastCaptureTime!).inSeconds;
      if (elapsed <= _recencyCacheSeconds) {
        return _buildLocationMap();
      }
    }

    // Fresh acquisition needed
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      final enabledAfterPrompt = await Geolocator.isLocationServiceEnabled();
      if (!enabledAfterPrompt) {
        throw Exception('GPS is disabled. Please enable location services.');
      }
    }

    await _ensurePermissions();

    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: timeoutSeconds),
      ),
    );

    _updateFromPosition(position);
    _lastCaptureTime = DateTime.now();

    return _buildLocationMap();
  }

  /// Starts periodic location capture at the given interval.
  ///
  /// Each capture stores the position to tb_logs via DatabaseHelper.
  /// Default interval: 60 seconds.
  void startPeriodicCapture({int intervalSeconds = _defaultPeriodicIntervalSeconds}) {
    stopPeriodicCapture();
    _periodicTimer = Timer.periodic(
      Duration(seconds: intervalSeconds),
      (_) => _periodicCaptureAndLog(),
    );
  }

  /// Stops the periodic location capture timer.
  void stopPeriodicCapture() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  // ── Private implementation ─────────────────────────────────────────────────

  /// Performs a single periodic capture and logs to database.
  Future<void> _periodicCaptureAndLog() async {
    try {
      await capturePosition();
      await _logPosition('');
    } catch (_) {
      // Silently skip if GPS unavailable during periodic capture
    }
  }

  /// Logs the current position to tb_logs in DatabaseHelper.
  ///
  /// [idCust] — Optional customer ID to associate with the log entry.
  Future<void> _logPosition(String idCust) async {
    final db = await DatabaseHelper.instance.database;
    final prefs = await SharedPreferences.getInstance();

    final sales = prefs.getString('sales_name') ?? '';
    final nokend = prefs.getString('nokend') ?? '';
    final tanggal = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    // Get root status from RootDetector if registered
    String statRoot = '0';
    try {
      final rootDetector = Get.find<RootDetector>();
      statRoot = rootDetector.statusString;
    } catch (_) {
      // RootDetector not registered yet, default to '0'
    }

    await db.insert('tb_logs', {
      'tanggal': tanggal,
      'nokend': nokend,
      'sales': sales,
      'lokasi': '${lastLatitude.value},${lastLongitude.value}',
      'altitude': lastAltitude.value.toString(),
      'kecepatan': lastSpeed.value.toString(),
      'akurasi': lastAccuracy.value.toString(),
      'rotasi': lastRotation.value.toString(),
      'stat_mock': isMockLocation.value ? '1' : '0',
      'stat_root': statRoot,
      'id_cust': idCust,
    });
  }

  /// Updates observable state from a [Position] object.
  void _updateFromPosition(Position position) {
    lastLatitude.value = position.latitude;
    lastLongitude.value = position.longitude;
    lastAltitude.value = position.altitude;
    lastSpeed.value = position.speed;
    lastAccuracy.value = position.accuracy;
    lastRotation.value = position.heading;
    isMockLocation.value = position.isMocked;
  }

  /// Builds a location data map from current observable state.
  Map<String, dynamic> _buildLocationMap() {
    return {
      'latitude': lastLatitude.value,
      'longitude': lastLongitude.value,
      'altitude': lastAltitude.value,
      'speed': lastSpeed.value,
      'accuracy': lastAccuracy.value,
      'rotation': lastRotation.value,
      'isMockLocation': isMockLocation.value,
      'lokasi': '${lastLatitude.value},${lastLongitude.value}',
    };
  }

  /// Ensures location permissions are granted. Throws if permanently denied.
  Future<void> _ensurePermissions() async {
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permissions are permanently denied. '
        'Please enable them in app settings.',
      );
    }
  }

  @override
  void onClose() {
    stopPeriodicCapture();
    super.onClose();
  }
}
