import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/routes.dart';
import '../../data/local/database_helper.dart';

class SplashController extends GetxController {
  static const _splashDuration = Duration(seconds: 2);

  final permissionDenied = false.obs;

  @override
  void onInit() {
    super.onInit();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(_splashDuration);

    // Request storage permission before any DB access
    final hasPermission = await _ensureStoragePermission();
    if (!hasPermission) {
      permissionDenied.value = true;
      return; // Don't navigate — show permission error in UI
    }

    final destination = await _determineDestination();
    Get.offAllNamed(destination);
  }

  /// Request storage permission. On Android 11+ this opens the system
  /// "All files access" settings page since MANAGE_EXTERNAL_STORAGE
  /// cannot be granted via a standard runtime dialog.
  Future<bool> _ensureStoragePermission() async {
    if (!Platform.isAndroid) return true;

    int sdkInt = 30; // Default to Android 11+ (safest assumption)
    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      sdkInt = androidInfo.version.sdkInt;
    } catch (e) {
      Get.log('[Splash] Failed to get device info: $e, assuming SDK 30+');
    }

    if (sdkInt >= 30) {
      // Android 11+ — MANAGE_EXTERNAL_STORAGE
      var status = await Permission.manageExternalStorage.status;
      if (status.isGranted) return true;

      // Request triggers the system "Allow all files access" page
      final result = await Permission.manageExternalStorage.request();
      return result.isGranted;
    } else {
      // Android 10 and below — standard storage permission
      var status = await Permission.storage.status;
      if (status.isGranted) return true;

      final result = await Permission.storage.request();
      return result.isGranted;
    }
  }

  /// Called from UI when user taps "Open Settings" button after denial.
  Future<void> openPermissionSettings() async {
    await openAppSettings();
  }

  /// Called when user returns to the app after granting permission manually.
  Future<void> retryPermission() async {
    permissionDenied.value = false;
    final hasPermission = await _ensureStoragePermission();
    if (hasPermission) {
      final destination = await _determineDestination();
      Get.offAllNamed(destination);
    } else {
      permissionDenied.value = true;
    }
  }

  Future<String> _determineDestination() async {
    final prefs = await SharedPreferences.getInstance();
    var serverAddress = prefs.getString('server_address') ?? '';
    var serverPort = prefs.getString('server_port') ?? '';

    // If SharedPreferences is empty, try reading from tb_setting (native "ip" key)
    if (serverAddress.isEmpty || serverPort.isEmpty) {
      try {
        final dbHelper = Get.find<DatabaseHelper>();
        final ipValue = await dbHelper.getSetting('ip');
        if (ipValue.isNotEmpty && ipValue.contains(':')) {
          final parts = ipValue.split(':');
          serverAddress = parts[0];
          serverPort = parts.length > 1 ? parts[1] : '';
          // Persist to SharedPreferences for next time
          await prefs.setString('server_address', serverAddress);
          await prefs.setString('server_port', serverPort);
        }
      } catch (e) {
        Get.log('[Splash] Cannot read ip from tb_setting: $e');
      }
    }

    // If no server connection is configured, go to settings first
    if (serverAddress.isEmpty || serverPort.isEmpty) {
      return AppRoutes.settings;
    }
    return AppRoutes.login;
  }
}
