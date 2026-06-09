import 'package:get/get.dart';
import '../presentation/splash/splash_binding.dart';
import '../presentation/splash/splash_view.dart';
import '../presentation/login/login_binding.dart';
import '../presentation/login/login_view.dart';
import '../presentation/dashboard/dashboard_binding.dart';
import '../presentation/dashboard/dashboard_view.dart';
import '../presentation/sales_order/rekap_sales_order_binding.dart';
import '../presentation/sales_order/rekap_sales_order_view.dart';
import '../presentation/sales_order/sales_order_entry_binding.dart';
import '../presentation/sales_order/sales_order_entry_view.dart';
import '../presentation/nota/rekap_nota_binding.dart';
import '../presentation/nota/rekap_nota_view.dart';
import '../presentation/nota/rinci_nota_binding.dart';
import '../presentation/nota/rinci_nota_view.dart';
import '../presentation/billing/billing_binding.dart';
import '../presentation/billing/billing_view.dart';
import '../presentation/payment/payment_binding.dart';
import '../presentation/payment/payment_view.dart';
import '../presentation/gift/gift_binding.dart';
import '../presentation/gift/gift_view.dart';
import '../presentation/calculator/calculator_binding.dart';
import '../presentation/calculator/calculator_view.dart';
import '../presentation/report/report_binding.dart';
import '../presentation/report/report_view.dart';
import '../presentation/scanner/scanner_binding.dart';
import '../presentation/scanner/scanner_view.dart';
import '../presentation/stock_loading/stock_loading_binding.dart';
import '../presentation/stock_loading/stock_loading_view.dart';
import '../presentation/settings/settings_binding.dart';
import '../presentation/settings/settings_view.dart';
import '../presentation/attendance/attendance_binding.dart';
import '../presentation/attendance/attendance_view.dart';
import '../presentation/sample/sample_binding.dart';
import '../presentation/sample/sample_view.dart';
import '../presentation/marketing_sample/marketing_sample_binding.dart';
import '../presentation/marketing_sample/marketing_sample_view.dart';
import '../presentation/pkb/pkb_binding.dart';
import '../presentation/pkb/pkb_view.dart';
import '../presentation/competitor/competitor_binding.dart';
import '../presentation/competitor/competitor_view.dart';
import '../presentation/rider_cost/rider_cost_binding.dart';
import '../presentation/rider_cost/rider_cost_view.dart';
import '../presentation/visit/visit_binding.dart';
import '../presentation/visit/visit_view.dart';
import '../presentation/target/target_binding.dart';
import '../presentation/target/target_view.dart';
import '../presentation/average_purchase/average_purchase_binding.dart';
import '../presentation/average_purchase/average_purchase_view.dart';
import '../presentation/route_time/route_time_binding.dart';
import '../presentation/route_time/route_time_view.dart';
import '../presentation/sync/sync_binding.dart';
import '../presentation/sync/sync_view.dart';
import '../presentation/update/update_binding.dart';
import '../presentation/update/update_view.dart';
import '../presentation/lembar_kelilingan/lembar_kelilingan_binding.dart';
import '../presentation/lembar_kelilingan/lembar_kelilingan_view.dart';
import '../presentation/selisih/selisih_binding.dart';
import '../presentation/selisih/selisih_view.dart';

/// Named routes for the app.
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String rekapSalesOrder = '/rekap-so';
  static const String salesOrderEntry = '/sales-order-entry';
  static const String rekapNota = '/rekap-nota';
  static const String rinciNota = '/rinci-nota';
  static const String billing = '/billing';
  static const String payment = '/payment';
  static const String gift = '/gift';
  static const String report = '/report';
  static const String calculator = '/calculator';
  static const String scanner = '/scanner';
  static const String stockLoading = '/stock-loading';
  static const String settings = '/settings';
  static const String attendance = '/attendance';
  static const String sample = '/sample';
  static const String marketingSample = '/marketing-sample';
  static const String pkb = '/pkb';
  static const String competitor = '/competitor';
  static const String riderCost = '/rider-cost';
  static const String visit = '/visit';
  static const String target = '/target';
  static const String averagePurchase = '/average-purchase';
  static const String routeTime = '/route-time';
  static const String sync = '/sync';
  static const String appUpdate = '/update';
  static const String lembarKelilingan = '/lembar-kelilingan';
  static const String selisih = '/selisih';
}

/// GetX page configuration.
class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.rekapSalesOrder,
      page: () => const RekapSalesOrderView(),
      binding: RekapSalesOrderBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.salesOrderEntry,
      page: () => const SalesOrderEntryView(),
      binding: SalesOrderEntryBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.rekapNota,
      page: () => const RekapNotaView(),
      binding: RekapNotaBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.rinciNota,
      page: () => const RinciNotaView(),
      binding: RinciNotaBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.billing,
      page: () => const BillingView(),
      binding: BillingBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.payment,
      page: () => const PaymentView(),
      binding: PaymentBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.gift,
      page: () => const GiftView(),
      binding: GiftBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.report,
      page: () => const ReportView(),
      binding: ReportBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.calculator,
      page: () => const CalculatorView(),
      binding: CalculatorBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.scanner,
      page: () => const ScannerView(),
      binding: ScannerBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.stockLoading,
      page: () => const StockLoadingView(),
      binding: StockLoadingBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.attendance,
      page: () => const AttendanceView(),
      binding: AttendanceBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.sample,
      page: () => const SampleView(),
      binding: SampleBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.marketingSample,
      page: () => const MarketingSampleView(),
      binding: MarketingSampleBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.pkb,
      page: () => const PkbView(),
      binding: PkbBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.competitor,
      page: () => const CompetitorView(),
      binding: CompetitorBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.riderCost,
      page: () => const RiderCostView(),
      binding: RiderCostBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.visit,
      page: () => const VisitView(),
      binding: VisitBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.target,
      page: () => const TargetView(),
      binding: TargetBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.averagePurchase,
      page: () => const AveragePurchaseView(),
      binding: AveragePurchaseBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.routeTime,
      page: () => const RouteTimeView(),
      binding: RouteTimeBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.sync,
      page: () => const SyncView(),
      binding: SyncBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.appUpdate,
      page: () => const UpdateView(),
      binding: UpdateBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.lembarKelilingan,
      page: () => const LembarKelilinganView(),
      binding: LembarKelilinganBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppRoutes.selisih,
      page: () => const SelisihView(),
      binding: SelisihBinding(),
      transition: Transition.rightToLeftWithFade,
      transitionDuration: const Duration(milliseconds: 400),
    ),
  ];
}
