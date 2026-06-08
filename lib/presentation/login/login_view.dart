import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';
import '../../data/models/kelilingan_model.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient background ────────────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.primary,
                  cs.primary.withAlpha(200),
                  cs.primaryContainer,
                  cs.surface,
                ],
                stops: const [0.0, 0.3, 0.6, 1.0],
              ),
            ),
          ),

          // ── Decorative circles ─────────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(25),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(15),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Logo & branding ───────────────────────────
                    _buildLogo(cs),
                    const SizedBox(height: 40),

                    // ── Glass card ───────────────────────────────
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: cs.surface.withAlpha(200),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withAlpha(30),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(30),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Masuk ke Akun',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Obx(() => Text(
                                    controller.syncStatus.value,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: cs.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                    textAlign: TextAlign.center,
                                  )),
                              const SizedBox(height: 24),

                              // ── User dropdown ─────────────────
                              _buildUserDropdown(context),
                              const SizedBox(height: 16),

                              // ── Password field ────────────────
                              _buildPasswordField(context),
                              const SizedBox(height: 12),

                              // ── Offline toggle ────────────────
                              _buildOfflineToggle(context),
                              const SizedBox(height: 24),

                              // ── Error message ─────────────────
                              Obx(() {
                                if (controller.errorMessage.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: cs.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.error_outline,
                                          color: cs.error, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          controller.errorMessage.value,
                                          style: TextStyle(
                                            color: cs.onErrorContainer,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),

                              // ── Login button ──────────────────
                              _buildLoginButton(context),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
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
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: cs.primary),
                        const SizedBox(height: 16),
                        Obx(() => Text(
                              controller.syncStatus.value,
                              style: Theme.of(context).textTheme.bodyMedium,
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

  Widget _buildLogo(ColorScheme cs) {
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withAlpha(60),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(
            Icons.storefront_rounded,
            size: 48,
            color: cs.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'IRASA SALES',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 3,
            shadows: [
              Shadow(
                color: Colors.black.withAlpha(50),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Mobile Sales Management',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withAlpha(200),
            fontWeight: FontWeight.w400,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildUserDropdown(BuildContext context) {
    return Obx(() {
      final userList = controller.users;
      return DropdownButtonFormField<KelilinganModel>(
        decoration: InputDecoration(
          labelText: 'Pilih Sales',
          prefixIcon: Icon(Icons.person_outline,
              color: Theme.of(context).colorScheme.primary),
        ),
        value: controller.selectedUser.value,
        items: userList
            .map((u) => DropdownMenuItem(
                  value: u,
                  child: Text(u.nama, overflow: TextOverflow.ellipsis),
                ))
            .toList(),
        onChanged: controller.selectUser,
        isExpanded: true,
      );
    });
  }

  Widget _buildPasswordField(BuildContext context) {
    return TextField(
      controller: controller.passwordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: Icon(Icons.lock_outline,
            color: Theme.of(context).colorScheme.primary),
      ),
      onSubmitted: (_) => controller.login(),
    );
  }

  Widget _buildOfflineToggle(BuildContext context) {
    return Obx(() => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Mode Offline',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          subtitle: Text(
            controller.isOffline.value
                ? 'Login tanpa koneksi internet'
                : 'Login dengan sinkronisasi data',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
          value: controller.isOffline.value,
          onChanged: controller.toggleOffline,
          thumbColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.primary),
          dense: true,
        ));
  }

  Widget _buildLoginButton(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 56,
          child: ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.login,
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 6,
              shadowColor: cs.primary.withAlpha(100),
            ),
            child: controller.isLoading.value
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: cs.onPrimary,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login_rounded, size: 22),
                      SizedBox(width: 10),
                      Text('MASUK',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
          ),
        ));
  }
}
