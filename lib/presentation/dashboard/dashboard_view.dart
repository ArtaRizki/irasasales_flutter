import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../shared/native_menu_card.dart';
import '../shared/native_menu_item.dart';
import 'dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NativeColors.backgroundGray,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── App name card with version ribbon ───────────────
              _buildAppNameCard(),

              const SizedBox(height: 8),

              // ── 2-column menu grid ─────────────────────────────
              _buildMenuGrid(),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// App name card: dark background, Adamina font, 8dp radius, 50dp horizontal padding.
  /// Version ribbon positioned at top-right (70x70dp) with gold version text.
  Widget _buildAppNameCard() {
    return Stack(
      children: [
        // Dark card with app name
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF303030), // cardview_dark_background tint
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'IRASA Sales',
            style: NativeFonts.appTitle(),
            textAlign: TextAlign.center,
          ),
        ),

        // Version ribbon at top-right
        Positioned(
          top: 16,
          right: 16,
          child: SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              children: [
                Image.asset(
                  'assets/images/ribbon.png',
                  width: 70,
                  height: 70,
                  fit: BoxFit.fill,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
                Positioned.fill(
                  child: Center(
                    child: Transform.rotate(
                      angle: 0.785398, // 45 degrees (matching native -315 degrees)
                      child: const Text(
                        'v5.0.5',
                        style: TextStyle(
                          color: NativeColors.versionGold,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 2-column GridView with NativeMenuCard widgets from NativeMenuItem.dashboardItems.
  Widget _buildMenuGrid() {
    final items = NativeMenuItem.dashboardItems;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 120 / 93,
      children: items.map((item) {
        return NativeMenuCard(
          tintColor: item.tintColor,
          iconAsset: item.iconAsset,
          label: item.label,
          onTap: () => Get.toNamed(item.route),
        );
      }).toList(),
    );
  }
}
