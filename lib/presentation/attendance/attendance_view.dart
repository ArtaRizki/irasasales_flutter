import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'attendance_controller.dart';

/// View for the Attendance module.
///
/// Displays current date, time, GPS coordinates with a loading state,
/// a submit button (disabled when loading or GPS not captured),
/// error messages for GPS timeout, and a success indicator after submission.
///
/// Requirements: 1.1, 1.2, 1.4
class AttendanceView extends GetView<AttendanceController> {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Absensi'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isSubmitted.value) {
          return _buildSuccessState(context, cs);
        }
        return _buildFormState(context, cs);
      }),
    );
  }

  Widget _buildFormState(BuildContext context, ColorScheme cs) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Date & Time Card ────────────────────────────────────
          _buildDateTimeCard(context, cs),
          const SizedBox(height: 16),

          // ── Location Card ──────────────────────────────────────
          _buildLocationCard(context, cs),
          const SizedBox(height: 16),

          // ── Error Message ──────────────────────────────────────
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
                  Icon(Icons.error_outline, color: cs.error, size: 20),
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

          // ── Retry button (when GPS failed) ─────────────────────
          Obx(() {
            if (controller.errorMessage.isNotEmpty &&
                !controller.isLocationCaptured.value &&
                !controller.isLoading.value) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: OutlinedButton.icon(
                  onPressed: controller.captureLocation,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Ulang GPS'),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // ── Submit Button ──────────────────────────────────────
          Obx(() => ElevatedButton.icon(
                onPressed: _canSubmit() ? controller.submitAttendance : null,
                icon: controller.isLoading.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.onPrimary,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  controller.isLoading.value ? 'Memproses...' : 'Submit Absensi',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildDateTimeCard(BuildContext context, ColorScheme cs) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Tanggal & Waktu',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildInfoTile(
                    context,
                    label: 'Tanggal',
                    value: controller.currentDate.value,
                    icon: Icons.date_range,
                  ),
                ),
                Expanded(
                  child: _buildInfoTile(
                    context,
                    label: 'Waktu',
                    value: controller.currentTime.value,
                    icon: Icons.access_time,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, ColorScheme cs) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Lokasi GPS',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                if (controller.isLoading.value)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.primary,
                    ),
                  ),
              ],
            ),
            const Divider(height: 24),
            if (controller.isLoading.value && !controller.isLocationCaptured.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Menangkap lokasi GPS...'),
                    ],
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _buildInfoTile(
                      context,
                      label: 'Latitude',
                      value: controller.isLocationCaptured.value
                          ? controller.latitude.value.toStringAsFixed(6)
                          : '-',
                      icon: Icons.north,
                    ),
                  ),
                  Expanded(
                    child: _buildInfoTile(
                      context,
                      label: 'Longitude',
                      value: controller.isLocationCaptured.value
                          ? controller.longitude.value.toStringAsFixed(6)
                          : '-',
                      icon: Icons.east,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoTile(
                      context,
                      label: 'Akurasi',
                      value: controller.isLocationCaptured.value
                          ? '${controller.accuracy.value.toStringAsFixed(1)} m'
                          : '-',
                      icon: Icons.gps_fixed,
                    ),
                  ),
                  Expanded(
                    child: _buildInfoTile(
                      context,
                      label: 'Mock Location',
                      value: controller.isMockLocation.value ? 'Ya' : 'Tidak',
                      icon: Icons.security,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState(BuildContext context, ColorScheme cs) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.green.shade600,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Absensi Berhasil!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Data absensi telah disimpan.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${controller.currentDate.value} ${controller.currentTime.value}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali'),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  bool _canSubmit() {
    return !controller.isLoading.value && controller.isLocationCaptured.value;
  }
}
