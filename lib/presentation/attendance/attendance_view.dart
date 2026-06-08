import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/native_colors.dart';
import '../../app/native_fonts.dart';
import '../shared/native_form_widgets.dart';
import '../shared/native_toolbar.dart';
import 'attendance_controller.dart';

/// View for the Attendance module matching native `activity_absensi.xml`.
///
/// Layout:
/// - NativeToolbar titled "PENJUALAN"
/// - Subtitle "Absensi" in green 25sp
/// - RefreshIndicator wrapping the content
/// - Vehicle plate spinner (120dp) + kilometer input (200dp, max 11 chars)
/// - BBM switch + "Absen!" button horizontally centered
/// - Photo area (300x300dp) + status text + "Upload foto" button
/// - CircularProgressIndicator during loading
///
/// Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6
class AttendanceView extends GetView<AttendanceController> {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Toolbar (Req 11.1) ─────────────────────────────────────
            const NativeToolbar(title: 'PENJUALAN'),

            // ── Subtitle (Req 11.1) ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Absensi',
                style: NativeFonts.subtitle(),
              ),
            ),

            // ── Content with pull-to-refresh (Req 11.2) ────────────────
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  // ── Loading indicator (Req 11.6) ───────────────────────
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                return RefreshIndicator(
                  onRefresh: controller.captureLocation,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Column(
                      children: [
                        // ── Vehicle plate + Kilometer row (Req 11.3) ──────
                        _buildVehicleKilometerRow(),
                        const SizedBox(height: 16),

                        // ── BBM switch + Absen button row (Req 11.4) ──────
                        _buildBbmAbsenRow(),
                        const SizedBox(height: 16),

                        // ── Photo area (Req 11.5) ─────────────────────────
                        _buildPhotoArea(),
                        const SizedBox(height: 16),

                        // ── Error message ─────────────────────────────────
                        _buildErrorMessage(),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// Vehicle plate spinner (120dp width, 90dp height) and
  /// kilometer input (200dp width, max 11 chars) arranged horizontally.
  Widget _buildVehicleKilometerRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Vehicle plate spinner (Req 11.3)
        SizedBox(
          width: 120,
          height: 90,
          child: NativeSpinner<String>(
            items: const [
              DropdownMenuItem(value: '', child: Text('Nopol')),
            ],
            value: '',
            onChanged: (_) {},
            hint: 'Nopol',
          ),
        ),
        const SizedBox(width: 8),
        // Kilometer input (Req 11.3)
        const NativeTextField(
          width: 200,
          maxLength: 11,
          hint: 'Kilometer Kendaraan',
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  /// BBM switch toggle and "Absen!" button with white text,
  /// arranged horizontally and centered.
  Widget _buildBbmAbsenRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // BBM switch (Req 11.4)
        const NativeSwitch(
          value: false,
          label: 'BBM',
        ),
        const SizedBox(width: 16),
        // Absen! button (Req 11.4)
        ElevatedButton(
          onPressed: controller.submitAttendance,
          style: ElevatedButton.styleFrom(
            backgroundColor: NativeColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text(
            'Absen!',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  /// Photo area: 300dp x 300dp Image widget, status text, and upload button.
  Widget _buildPhotoArea() {
    return Column(
      children: [
        // Photo container (Req 11.5)
        Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: NativeColors.hintGray),
            color: Colors.grey.shade200,
          ),
          child: const Center(
            child: Icon(
              Icons.photo_camera,
              size: 64,
              color: NativeColors.hintGray,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Status text (Req 11.5)
        const Text(
          'Status Absen Foto',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        // Upload foto button (Req 11.5)
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: NativeColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Upload foto'),
        ),
      ],
    );
  }

  /// Displays error message if present.
  Widget _buildErrorMessage() {
    return Obx(() {
      if (controller.errorMessage.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          controller.errorMessage.value,
          style: const TextStyle(
            color: Colors.red,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      );
    });
  }
}
