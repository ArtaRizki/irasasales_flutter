import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'sync_controller.dart';

/// View for the Sync module.
///
/// Displays sync progress (current step name + completed/total), disables
/// back navigation during sync via PopScope, and shows a summary
/// of each step result when complete.
///
/// Requirements: 18.3, 18.5, 18.7, 18.8
class SyncView extends GetView<SyncController> {
  const SyncView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Requirement 18.7: Disable navigation/back during sync
      return PopScope(
        canPop: !controller.isSyncing.value,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Sinkronisasi'),
            centerTitle: true,
            automaticallyImplyLeading: !controller.isSyncing.value,
          ),
          body: _buildBody(context),
        ),
      );
    });
  }

  Widget _buildBody(BuildContext context) {
    // Show error if no connectivity (Req 18.8)
    if (controller.errorMessage.value.isNotEmpty && !controller.isSyncing.value) {
      return _buildErrorState(context);
    }

    // Show progress while syncing (Req 18.3)
    if (controller.isSyncing.value) {
      return _buildSyncProgress(context);
    }

    // Show summary after sync completes (Req 18.5)
    if (controller.syncResults.isNotEmpty) {
      return _buildSyncSummary(context);
    }

    // Initial state — ready to sync
    return _buildReadyState(context);
  }

  // ═══════════════════════════════════════════════════════════════
  // READY STATE
  // ═══════════════════════════════════════════════════════════════

  Widget _buildReadyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sync_rounded,
              size: 80,
              color: cs.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Sinkronisasi Data',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sinkronkan data master dan upload transaksi ke server.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.startFullSync,
                icon: const Icon(Icons.sync),
                label: const Text(
                  'Mulai Sinkronisasi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ERROR STATE (Requirement 18.8)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildErrorState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 80,
              color: cs.error,
            ),
            const SizedBox(height: 24),
            Text(
              'Tidak Ada Koneksi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.error,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              controller.errorMessage.value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () {
                controller.errorMessage.value = '';
                controller.startFullSync();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SYNC PROGRESS (Requirement 18.3)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSyncProgress(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final completed = controller.completedSteps.value;
    final total = controller.totalSteps.value;
    final progress = total > 0 ? completed / total : 0.0;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular progress indicator with percentage
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: cs.surfaceContainerHighest,
                  color: cs.primary,
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.primary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Current step name
          Text(
            controller.currentStep.value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),

          // Step count
          Text(
            '$completed / $total langkah selesai',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: cs.outline,
                ),
          ),
          const SizedBox(height: 24),

          // Linear progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: cs.surfaceContainerHighest,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Jangan tutup aplikasi selama proses sinkronisasi.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: cs.outline,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SYNC SUMMARY (Requirement 18.5)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSyncSummary(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final results = controller.syncResults;
    final successCount = results.where((r) => r['success'] == true).length;
    final failCount = results.where((r) => r['success'] == false).length;

    return Column(
      children: [
        // Summary header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          color: failCount == 0
              ? Colors.green.shade50
              : Colors.orange.shade50,
          child: Column(
            children: [
              Icon(
                failCount == 0 ? Icons.check_circle : Icons.warning_rounded,
                size: 48,
                color: failCount == 0 ? Colors.green : Colors.orange,
              ),
              const SizedBox(height: 12),
              Text(
                'Sinkronisasi Selesai',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '$successCount berhasil, $failCount gagal',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.outline,
                    ),
              ),
            ],
          ),
        ),

        // Step results list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final result = results[index];
              final success = result['success'] as bool;
              final step = result['step'] as String;
              final count = result['count'] as int;
              final error = result['error'] as String;

              return ListTile(
                leading: Icon(
                  success ? Icons.check_circle : Icons.error,
                  color: success ? Colors.green : cs.error,
                  size: 24,
                ),
                title: Text(
                  step,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                subtitle: success
                    ? (count > 0
                        ? Text('$count record(s) synced',
                            style: TextStyle(fontSize: 12, color: cs.outline))
                        : null)
                    : Text(
                        error,
                        style: TextStyle(fontSize: 12, color: cs.error),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                dense: true,
              );
            },
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    controller.syncResults.clear();
                    controller.errorMessage.value = '';
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Sync Ulang'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.done),
                  label: const Text('Selesai'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
