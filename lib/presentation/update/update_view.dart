import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'update_controller.dart';

/// View for the Update (APK Update) module.
///
/// Displays current version, checks for updates, shows download progress,
/// and triggers installation.
///
/// Requirements: 20.1, 20.2, 20.3, 20.4, 20.5
class UpdateView extends GetView<UpdateController> {
  const UpdateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Aplikasi'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current version
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Versi Saat Ini',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Obx(() => Text(
                          controller.currentVersion.value,
                          style: Theme.of(context).textTheme.headlineSmall,
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Error message
            Obx(() => controller.errorMessage.value.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      controller.errorMessage.value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox.shrink()),

            // Download progress
            Obx(() => controller.downloadProgress.value > 0 &&
                    controller.downloadProgress.value < 1.0
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          value: controller.downloadProgress.value,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(controller.downloadProgress.value * 100).toStringAsFixed(0)}%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink()),

            // Check for update button
            Obx(() => ElevatedButton.icon(
                  onPressed: controller.isChecking.value || controller.isDownloading.value
                      ? null
                      : controller.checkForUpdate,
                  icon: const Icon(Icons.refresh_rounded),
                  label: controller.isChecking.value
                      ? const Text('Memeriksa...')
                      : const Text('Cek Pembaruan'),
                )),

            const SizedBox(height: 12),

            // Download and install button
            Obx(() => controller.isUpdateAvailable.value
                ? ElevatedButton.icon(
                    onPressed: controller.isDownloading.value
                        ? null
                        : controller.downloadAndInstall,
                    icon: const Icon(Icons.download_rounded),
                    label: controller.isDownloading.value
                        ? const Text('Mengunduh...')
                        : Text('Update ke ${controller.newVersion.value}'),
                  )
                : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}
