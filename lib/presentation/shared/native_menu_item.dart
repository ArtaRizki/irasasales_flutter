import 'package:flutter/material.dart';

import '../../app/native_colors.dart';
import '../../app/routes.dart';

/// Model representing a menu item on the native-style dashboard grid.
///
/// Each item maps to a card in the 2-column dashboard layout with a
/// tinted background, PNG icon, and navigation route.
class NativeMenuItem {
  final String label;
  final String iconAsset;
  final Color tintColor;
  final String route;

  const NativeMenuItem({
    required this.label,
    required this.iconAsset,
    required this.tintColor,
    required this.route,
  });

  /// All dashboard menu items matching the native app's activity_menu.xml grid
  /// with their corresponding tint colors and icon assets.
  static const List<NativeMenuItem> dashboardItems = [
    NativeMenuItem(
      label: 'Nota',
      iconAsset: 'assets/images/nota.png',
      tintColor: NativeColors.notaKuning,
      route: AppRoutes.rekapNota,
    ),
    NativeMenuItem(
      label: 'Tagihan',
      iconAsset: 'assets/images/ic_tagihan.png',
      tintColor: NativeColors.tagihan,
      route: AppRoutes.billing,
    ),
    NativeMenuItem(
      label: 'Sales Order',
      iconAsset: 'assets/images/ic_salesorder.png',
      tintColor: NativeColors.salesOrder,
      route: AppRoutes.rekapSalesOrder,
    ),
    NativeMenuItem(
      label: 'Sinkron',
      iconAsset: 'assets/images/sync2.png',
      tintColor: NativeColors.sinkron,
      route: AppRoutes.sync,
    ),
    NativeMenuItem(
      label: 'Absensi',
      iconAsset: 'assets/images/ic_absensi.png',
      tintColor: NativeColors.absensi,
      route: AppRoutes.attendance,
    ),
    NativeMenuItem(
      label: 'Waktu Keliling',
      iconAsset: 'assets/images/ic_waktu_keliling.png',
      tintColor: NativeColors.waktuKeliling,
      route: AppRoutes.routeTime,
    ),
    NativeMenuItem(
      label: 'Minta Muat',
      iconAsset: 'assets/images/ic_muat.png',
      tintColor: NativeColors.mintaMuat,
      route: AppRoutes.stockLoading,
    ),
    NativeMenuItem(
      label: 'Kompetitor',
      iconAsset: 'assets/images/ic_kompetitor.png',
      tintColor: NativeColors.kompetitor,
      route: AppRoutes.competitor,
    ),
    NativeMenuItem(
      label: 'Sampel',
      iconAsset: 'assets/images/ic_sampel.png',
      tintColor: NativeColors.sampel,
      route: AppRoutes.sample,
    ),
    NativeMenuItem(
      label: 'Sampel Mkt',
      iconAsset: 'assets/images/ic_samplev3.png',
      tintColor: NativeColors.sampelMkt,
      route: AppRoutes.marketingSample,
    ),
    NativeMenuItem(
      label: 'Customer/PKB',
      iconAsset: 'assets/images/ic_pkb.png',
      tintColor: NativeColors.customerPkb,
      route: AppRoutes.pkb,
    ),
    NativeMenuItem(
      label: 'Hadiah Poin',
      iconAsset: 'assets/images/ic_loyalty.png',
      tintColor: NativeColors.hadiahPoin,
      route: AppRoutes.gift,
    ),
    NativeMenuItem(
      label: 'Target',
      iconAsset: 'assets/images/target.png',
      tintColor: NativeColors.target,
      route: AppRoutes.target,
    ),
  ];
}
