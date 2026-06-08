import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Service that detects whether the device is rooted/compromised.
///
/// Uses a method channel to native Android code to perform root checks
/// including: su binary presence, busybox binary, root management apps,
/// root cloaking apps, dangerous system properties, test-keys in build
/// tags, and system partition write access.
///
/// The result is cached for the session duration. On detection error,
/// defaults to "rooted" (fail-safe) to maintain data integrity.
class RootDetector extends GetxService {
  static const _channel = MethodChannel('com.example.irasasales_flutter/root_detector');

  /// Observable root status. `true` means device is rooted or detection failed.
  var isRooted = false.obs;

  /// Whether the detection has already been performed this session.
  bool _hasChecked = false;

  /// Initializes the service by performing the root detection check.
  /// Called once at app startup; result is cached for the session.
  Future<RootDetector> init() async {
    await _checkRootIndicators();
    return this;
  }

  /// Performs the native root detection check via method channel.
  /// Defaults to rooted (true) on any error — fail-safe posture.
  Future<bool> _checkRootIndicators() async {
    if (_hasChecked) return isRooted.value;

    try {
      final bool result = await _channel.invokeMethod('checkRoot');
      isRooted.value = result;
    } on PlatformException {
      // Fail-safe: default to rooted on platform error
      isRooted.value = true;
    } on MissingPluginException {
      // Fail-safe: default to rooted if channel not available
      isRooted.value = true;
    } catch (_) {
      // Fail-safe: default to rooted on any unexpected error
      isRooted.value = true;
    }

    _hasChecked = true;
    return isRooted.value;
  }

  /// Returns "1" if rooted, "0" if not rooted.
  /// Used for inclusion in log records (stat_root field).
  String get statusString => isRooted.value ? '1' : '0';
}
