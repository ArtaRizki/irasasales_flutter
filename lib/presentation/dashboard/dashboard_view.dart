import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dashboard_controller.dart';
import '../../app/routes.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── App Bar ────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                tooltip: 'Logout',
                onPressed: () => _showLogoutDialog(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      cs.primary,
                      cs.primaryContainer,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 60),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.white.withAlpha(50),
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Obx(() => Text(
                                        controller.salesName.value,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      )),
                                  const SizedBox(height: 2),
                                  Obx(() => Text(
                                        'Kel: ${controller.salesKel.value} • ${controller.salesCabang.value}',
                                        style: TextStyle(
                                          color: Colors.white.withAlpha(200),
                                          fontSize: 13,
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              title: const Text('Dashboard'),
              centerTitle: true,
            ),
          ),

          // ── Info cards ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _InfoMiniCard(
                      icon: Icons.calendar_today_rounded,
                      label: 'Tanggal',
                      valueWidget: Obx(() => Text(
                            controller.tanggal.value,
                            style: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          )),
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoMiniCard(
                      icon: Icons.local_shipping_rounded,
                      label: 'Kendaraan',
                      valueWidget: Obx(() => Text(
                            controller.kendaraan.value.isEmpty
                                ? '-'
                                : controller.kendaraan.value,
                            style: textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          )),
                      color: cs.tertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Menu header ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Text(
                'Menu Utama',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),

          // ── Menu grid ──────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            sliver: SliverGrid.count(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.92,
              children: _menuItems
                  .map((item) => _MenuTile(item: item))
                  .toList(),
            ),
          ),

          // ── Bottom spacer ──────────────────────────────────────
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.logout();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// MENU DATA
// Mirrors MenuActivity.java menu items — all modules wired
// ═══════════════════════════════════════════════════════════════

class _MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final String? route;

  const _MenuItem({
    required this.title,
    required this.icon,
    required this.color,
    this.route,
  });
}

const List<_MenuItem> _menuItems = [
  _MenuItem(
    title: 'Sales Order',
    icon: Icons.shopping_cart_rounded,
    color: Color(0xFF1565C0),
    route: AppRoutes.rekapSalesOrder,
  ),
  _MenuItem(
    title: 'Nota',
    icon: Icons.receipt_long_rounded,
    color: Color(0xFF2E7D32),
    route: AppRoutes.rekapNota,
  ),
  _MenuItem(
    title: 'Kalkulator',
    icon: Icons.calculate_rounded,
    color: Color(0xFF6A1B9A),
    route: AppRoutes.calculator,
  ),
  _MenuItem(
    title: 'Tagihan',
    icon: Icons.request_page_rounded,
    color: Color(0xFFE65100),
    route: AppRoutes.billing,
  ),
  _MenuItem(
    title: 'PKB',
    icon: Icons.assignment_rounded,
    color: Color(0xFF00838F),
    route: AppRoutes.pkb,
  ),
  _MenuItem(
    title: 'Absensi',
    icon: Icons.fingerprint_rounded,
    color: Color(0xFFC62828),
    route: AppRoutes.attendance,
  ),
  _MenuItem(
    title: 'Sampel',
    icon: Icons.science_rounded,
    color: Color(0xFF4527A0),
    route: AppRoutes.sample,
  ),
  _MenuItem(
    title: 'Sampel Marketing',
    icon: Icons.campaign_rounded,
    color: Color(0xFF7B1FA2),
    route: AppRoutes.marketingSample,
  ),
  _MenuItem(
    title: 'Hadiah',
    icon: Icons.card_giftcard_rounded,
    color: Color(0xFFF9A825),
    route: AppRoutes.gift,
  ),
  _MenuItem(
    title: 'Kompetitor',
    icon: Icons.people_outline_rounded,
    color: Color(0xFFD84315),
    route: AppRoutes.competitor,
  ),
  _MenuItem(
    title: 'Biaya Rider',
    icon: Icons.attach_money_rounded,
    color: Color(0xFF00695C),
    route: AppRoutes.riderCost,
  ),
  _MenuItem(
    title: 'Kunjungan',
    icon: Icons.directions_walk_rounded,
    color: Color(0xFF1B5E20),
    route: AppRoutes.visit,
  ),
  _MenuItem(
    title: 'Target',
    icon: Icons.track_changes_rounded,
    color: Color(0xFF558B2F),
    route: AppRoutes.target,
  ),
  _MenuItem(
    title: 'Laporan',
    icon: Icons.bar_chart_rounded,
    color: Color(0xFF283593),
    route: AppRoutes.report,
  ),
  _MenuItem(
    title: 'Minta Muat',
    icon: Icons.local_shipping_outlined,
    color: Color(0xFF4E342E),
    route: AppRoutes.stockLoading,
  ),
  _MenuItem(
    title: 'Rata Ambil',
    icon: Icons.analytics_rounded,
    color: Color(0xFF0D47A1),
    route: AppRoutes.averagePurchase,
  ),
  _MenuItem(
    title: 'Waktu Keliling',
    icon: Icons.timer_rounded,
    color: Color(0xFF880E4F),
    route: AppRoutes.routeTime,
  ),
  _MenuItem(
    title: 'Sinkronisasi',
    icon: Icons.sync_rounded,
    color: Color(0xFF0277BD),
    route: AppRoutes.sync,
  ),
  _MenuItem(
    title: 'Setting',
    icon: Icons.settings_rounded,
    color: Color(0xFF546E7A),
    route: AppRoutes.settings,
  ),
  _MenuItem(
    title: 'Update APK',
    icon: Icons.system_update_rounded,
    color: Color(0xFF37474F),
    route: AppRoutes.appUpdate,
  ),
];

// ═══════════════════════════════════════════════════════════════
// WIDGETS
// ═══════════════════════════════════════════════════════════════

class _InfoMiniCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget valueWidget;
  final Color color;

  const _InfoMiniCard({
    required this.icon,
    required this.label,
    required this.valueWidget,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            valueWidget,
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (item.route != null) {
            Get.toNamed(item.route!);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Card(
          elevation: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: item.color.withAlpha(25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color, size: 28),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  item.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
