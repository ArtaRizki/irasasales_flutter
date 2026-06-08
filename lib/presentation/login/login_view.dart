import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';
import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../../data/models/kelilingan_model.dart';
import '../shared/native_bordered_section.dart';
import '../shared/native_form_widgets.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Tiled logo background matching loginbackground.xml ──
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/logo.jpg'),
                repeat: ImageRepeat.repeat,
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── App name card with version ribbon ─────────
                    _buildAppNameCard(),
                    const SizedBox(height: 16),

                    // ── Login card ───────────────────────────────
                    _buildLoginCard(),
                    const SizedBox(height: 16),

                    // ── Ganti Koneksi switch ─────────────────────
                    _buildConnectionSwitch(),
                    const SizedBox(height: 16),

                    // ── Error message ────────────────────────────
                    _buildErrorMessage(),
                  ],
                ),
              ),
            ),
          ),

          // ── Loading overlay ────────────────────────────────────
          Obx(() {
            if (!controller.isLoading.value) return const SizedBox.shrink();
            return Container(
              color: Colors.black.withAlpha(100),
              child: Center(
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: NativeColors.primary,
                        ),
                        const SizedBox(height: 16),
                        Obx(() => Text(
                              controller.syncStatus.value,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 14,
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// App name card: cardview_dark_background tint, Adamina 34sp white text,
  /// 16dp margin, 8dp corner radius, with version ribbon at top-right.
  Widget _buildAppNameCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Dark card with app title
          Card(
            color: const Color(0xFF1C1C1C), // cardview_dark_background
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            margin: EdgeInsets.zero,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Center(
                child: Text(
                  'IRASA SALES',
                  style: NativeFonts.appTitle(),
                ),
              ),
            ),
          ),

          // Version ribbon: 70x70dp positioned at top-right
          Positioned(
            top: -4,
            right: -4,
            child: SizedBox(
              width: 70,
              height: 70,
              child: Stack(
                children: [
                  // Ribbon image
                  Image.asset(
                    'assets/images/ribbon.png',
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                  // Version text rotated -315 degrees (= 45 degrees)
                  Center(
                    child: Transform.rotate(
                      angle: -315 * math.pi / 180,
                      child: const Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: NativeColors.versionGold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Login card: 270dp height, User spinner, Password field, Login button,
  /// 20dp horizontal margin.
  Widget _buildLoginCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 4,
        child: SizedBox(
          height: 270,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── User spinner (NativeBorderedSection + NativeSpinner) ──
                NativeBorderedSection(
                  label: 'User',
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  child: Obx(() {
                    final userList = controller.users;
                    return NativeSpinner<KelilinganModel>(
                      items: userList
                          .map((u) => DropdownMenuItem(
                                value: u,
                                child: Text(u.nama,
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      value: controller.selectedUser.value,
                      onChanged: controller.selectUser,
                      hint: 'Pilih User',
                    );
                  }),
                ),

                const SizedBox(height: 8),

                // ── Password field (NativeTextField with edittext_background) ──
                NativeTextField(
                  controller: controller.passwordController,
                  label: 'Password',
                  hint: 'Password',
                  obscureText: true,
                ),

                const SizedBox(height: 16),

                // ── Login button ──
                Obx(() => SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NativeColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "Ganti Koneksi" switch below login card.
  Widget _buildConnectionSwitch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Obx(() => NativeSwitch(
            value: controller.isOffline.value,
            onChanged: controller.toggleOffline,
            label: 'Ganti Koneksi',
          )),
    );
  }

  /// Error message display.
  Widget _buildErrorMessage() {
    return Obx(() {
      if (controller.errorMessage.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyle(
                    color: Colors.red.shade800,
                    fontSize: 13,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
