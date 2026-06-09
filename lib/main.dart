import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'app/routes.dart';
import 'app/theme.dart';
import 'data/local/database_helper.dart';
import 'data/providers/api_provider.dart';
import 'services/network_monitor.dart';
import 'services/location_service.dart';
import 'services/root_detector.dart';
import 'services/crash_reporter.dart';
import 'services/print_service.dart';
import 'services/kunci_harga_service.dart';
import 'services/lembar_kelilingan_service.dart';
import 'services/diskon_akumulasi_service.dart';
import 'services/promo_poin_service.dart';
import 'services/promo_harga_sync_service.dart';
import 'services/selisih_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait only (matching the Java app behavior)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Register global singletons
  Get.put<ApiProvider>(ApiProvider(), permanent: true);

  // Initialize infrastructure services in order (Req 23.5, 22.1, 24.1, 26.2)
  await initServices();

  runApp(const IrasaSalesApp());
}

/// Initializes infrastructure services in the required order:
/// NetworkMonitor → LocationService → RootDetector → CrashReporter.
/// PrintService is lazy-initialized (only created when first accessed).
Future<void> initServices() async {
  // 1. NetworkMonitor — connectivity monitoring (Req 23.5)
  await Get.putAsync<NetworkMonitor>(
    () => NetworkMonitor().init(),
    permanent: true,
  );

  // 2. LocationService — GPS tracking (Req 22.1)
  await Get.putAsync<LocationService>(
    () => LocationService().init(),
    permanent: true,
  );

  // 3. RootDetector — device integrity check (Req 24.1)
  await Get.putAsync<RootDetector>(
    () => RootDetector().init(),
    permanent: true,
  );

  // 4. CrashReporter — Firebase Crashlytics (Req 26.2)
  await Get.putAsync<CrashReporter>(
    () => CrashReporter().init(),
    permanent: true,
  );

  // 5. PrintService — lazy-initialized, only created when first used
  Get.lazyPut<PrintService>(() => PrintService(), fenix: true);

  // 6. DatabaseHelper — register singleton for services that use Get.find<DatabaseHelper>()
  Get.put<DatabaseHelper>(DatabaseHelper.instance, permanent: true);

  // 7. Business services — lazy-initialized with fenix for recreation on navigation
  Get.lazyPut<KunciHargaService>(() => KunciHargaService(), fenix: true);
  Get.lazyPut<LembarKelilinganService>(() => LembarKelilinganService(), fenix: true);
  Get.lazyPut<DiskonAkumulasiService>(() => DiskonAkumulasiService(), fenix: true);
  Get.lazyPut<PromoPoinService>(() => PromoPoinService(), fenix: true);
  Get.lazyPut<PromoHargaSyncService>(() => PromoHargaSyncService(), fenix: true);
  Get.lazyPut<SelisihManager>(() => SelisihManager(), fenix: true);
}

class IrasaSalesApp extends StatelessWidget {
  const IrasaSalesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Irasa Sales',
      debugShowCheckedModeBanner: false,

      // ── Themes ──────────────────────────────────────────────
      theme: AppTheme.light,
      themeMode: ThemeMode.light,

      // ── Routing ─────────────────────────────────────────────
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,

      // ── Default transition ──────────────────────────────────
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
