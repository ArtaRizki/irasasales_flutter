import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'settings_controller.dart';

/// View for the Settings module.
///
/// Displays current server address, port, and device ID fields.
/// Validates input and persists changes via the controller.
///
/// Requirements: 19.1, 19.2, 19.3, 19.4, 19.5, 19.6
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Server Connection Card ───────────────────────────────
              _buildConnectionCard(context),
              const SizedBox(height: 16),

              // ── Device Info Card ────────────────────────────────────
              _buildDeviceCard(context),
              const SizedBox(height: 24),

              // ── Error message ───────────────────────────────────────
              Obx(() {
                if (controller.errorMessage.value.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            controller.errorMessage.value,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              // ── Save button ─────────────────────────────────────────
              _buildSaveButton(context),
            ],
          ),
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CONNECTION CARD (Requirements 19.1, 19.3, 19.4)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildConnectionCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.dns_outlined, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Koneksi Server',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Divider(height: 24),

            // Server Address field
            _buildTextField(
              context,
              label: 'Alamat Server',
              hint: 'Contoh: 192.168.1.1 atau server.domain.com',
              icon: Icons.language,
              value: controller.serverAddress.value,
              errorText: controller.addressError.value,
              onChanged: (value) {
                controller.serverAddress.value = value;
                controller.addressError.value = '';
              },
            ),
            const SizedBox(height: 16),

            // Port field
            _buildTextField(
              context,
              label: 'Port',
              hint: 'Contoh: 8080 (1–65535)',
              icon: Icons.numbers,
              value: controller.serverPort.value,
              errorText: controller.portError.value,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                controller.serverPort.value = value;
                controller.portError.value = '';
              },
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // DEVICE CARD (Requirement 19.1)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildDeviceCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.phone_android, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Perangkat',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Divider(height: 24),

            // Device ID field
            _buildTextField(
              context,
              label: 'ID Perangkat (No HP)',
              hint: 'Masukkan nomor HP / ID perangkat',
              icon: Icons.badge_outlined,
              value: controller.deviceId.value,
              onChanged: (value) {
                controller.deviceId.value = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SAVE BUTTON (Requirements 19.2, 19.5)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSaveButton(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Obx(() => ElevatedButton.icon(
          onPressed: controller.isSaving.value ? null : _onSave,
          icon: controller.isSaving.value
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.onPrimary,
                  ),
                )
              : const Icon(Icons.save),
          label: Text(
            controller.isSaving.value ? 'Menyimpan...' : 'Simpan Pengaturan',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: cs.primary,
            foregroundColor: cs.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ));
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildTextField(
    BuildContext context, {
    required String label,
    required String hint,
    required IconData icon,
    required String value,
    required ValueChanged<String> onChanged,
    String errorText = '',
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        errorText: errorText.isNotEmpty ? errorText : null,
      ),
      keyboardType: keyboardType,
      onChanged: onChanged,
    );
  }

  Future<void> _onSave() async {
    final success = await controller.saveSettings();
    if (success) {
      Get.snackbar(
        'Berhasil',
        'Pengaturan berhasil disimpan',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade50,
        colorText: Colors.green.shade700,
        duration: const Duration(seconds: 2),
      );
    }
  }
}
