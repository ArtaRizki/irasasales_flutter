import 'dart:async';
import 'dart:isolate';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Infrastructure service for crash reporting via Firebase Crashlytics.
///
/// Captures Flutter framework errors, Dart asynchronous zone errors, and
/// platform-level (Android) crashes. When offline, Crashlytics queues
/// reports locally and sends them when connectivity is restored.
///
/// Requirements: 26.1, 26.2, 26.3, 26.4, 26.5
class CrashReporter extends GetxService {
  FirebaseCrashlytics? _crashlytics;

  /// Initializes Firebase and Crashlytics.
  ///
  /// Must be called after [WidgetsFlutterBinding.ensureInitialized] and
  /// before [runApp].
  Future<CrashReporter> init() async {
    // Initialize Firebase (required before any Firebase service is used)
    await Firebase.initializeApp();

    _crashlytics = FirebaseCrashlytics.instance;

    // Enable crash collection (Req 26.1)
    await _crashlytics!.setCrashlyticsCollectionEnabled(true);

    // Capture Flutter framework errors (Req 26.4)
    FlutterError.onError = _crashlytics!.recordFlutterFatalError;

    // Capture platform-level (Android/iOS) fatal crashes (Req 26.4)
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics!.recordError(error, stack, fatal: true);
      return true;
    };

    // Capture errors from other isolates (Req 26.4)
    Isolate.current.addErrorListener(RawReceivePort((pair) async {
      final List<dynamic> errorAndStacktrace = pair;
      await _crashlytics!.recordError(
        errorAndStacktrace.first,
        errorAndStacktrace.last as StackTrace?,
        fatal: true,
      );
    }).sendPort);

    return this;
  }

  /// Sets user-identifying custom keys on all subsequent crash reports.
  ///
  /// - [salesName]: The logged-in sales representative name
  /// - [deviceId]: The device identifier (no_hp / IMEI)
  /// - [route]: The current kelilingan route code
  ///
  /// Requirement: 26.2, 26.3
  void setUserIdentifier(String salesName, String deviceId, String route) {
    if (_crashlytics == null) return;

    // Set user identifier for Crashlytics dashboard
    _crashlytics!.setUserIdentifier(salesName);

    // Attach custom keys (Req 26.3)
    _crashlytics!.setCustomKey('sales_name', salesName);
    _crashlytics!.setCustomKey('device_id', deviceId);
    _crashlytics!.setCustomKey('current_route', route);
  }

  /// Records a non-fatal error to Crashlytics.
  ///
  /// If network is unavailable at the time of recording, Crashlytics
  /// automatically queues the report locally and sends it when connectivity
  /// is restored (Req 26.5 — handled by the Firebase Crashlytics SDK).
  ///
  /// Requirement: 26.1
  void recordError(dynamic exception, StackTrace? stackTrace) {
    if (_crashlytics == null) return;

    _crashlytics!.recordError(
      exception,
      stackTrace,
      fatal: false,
    );
  }

  @override
  void onClose() {
    // No cleanup needed — Crashlytics is managed by the Firebase SDK
    super.onClose();
  }
}
