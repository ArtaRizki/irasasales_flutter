import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'scanner_controller.dart';

/// View for the Scanner module.
///
/// Displays a full-screen camera preview with barcode detection overlay.
/// Handles camera errors, product not found state, and manual dismiss.
///
/// Requirements: 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7
class ScannerView extends GetView<ScannerController> {
  const ScannerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: controller.dismiss,
          tooltip: 'Tutup',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => controller.cameraController.toggleTorch(),
            tooltip: 'Flash',
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => controller.cameraController.switchCamera(),
            tooltip: 'Ganti Kamera',
          ),
        ],
      ),
      body: Obx(() {
        // Show error state if camera is unavailable or permission denied
        if (controller.errorMessage.value.isNotEmpty &&
            !controller.isScanning.value) {
          return _buildErrorState(context);
        }

        return Stack(
          children: [
            // Camera preview with barcode detection
            MobileScanner(
              controller: controller.cameraController,
              onDetect: (BarcodeCapture capture) {
                final barcodes = capture.barcodes;
                if (barcodes.isNotEmpty) {
                  final barcode = barcodes.first;
                  final value = barcode.rawValue;
                  if (value != null && value.isNotEmpty) {
                    controller.onBarcodeDetected(value);
                  }
                }
              },
              errorBuilder: (context, error, child) {
                // Requirement 14.4: Handle camera unavailable/permission denied
                String errorMsg;
                switch (error.errorCode) {
                  case MobileScannerErrorCode.permissionDenied:
                    errorMsg =
                        'Izin kamera ditolak. Berikan akses kamera untuk menggunakan scanner.';
                    break;
                  case MobileScannerErrorCode.controllerUninitialized:
                    errorMsg = 'Kamera tidak dapat diinisialisasi.';
                    break;
                  default:
                    errorMsg =
                        'Kamera tidak tersedia. Pastikan perangkat memiliki kamera yang berfungsi.';
                }
                // Report error back to controller
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  controller.onCameraError(errorMsg);
                });
                return _buildCameraError(context, errorMsg);
              },
            ),

            // Scanning overlay
            _buildScanOverlay(context),

            // Bottom info bar showing not-found message or instructions
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomBar(context),
            ),
          ],
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ERROR STATE (Requirement 14.4)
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
              Icons.no_photography_outlined,
              size: 80,
              color: cs.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Kamera Tidak Tersedia',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.dismiss,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali'),
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraError(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: cs.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurface, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SCAN OVERLAY (Requirement 14.1)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildScanOverlay(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scanAreaSize = constraints.maxWidth * 0.7;
        final left = (constraints.maxWidth - scanAreaSize) / 2;
        final top = (constraints.maxHeight - scanAreaSize) / 2.5;

        return Stack(
          children: [
            // Semi-transparent overlay around scan area
            ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Colors.black54,
                BlendMode.srcOut,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Positioned(
                    left: left,
                    top: top,
                    child: Container(
                      width: scanAreaSize,
                      height: scanAreaSize,
                      decoration: BoxDecoration(
                        color: Colors.red, // Any opaque color for cutout
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Corner markers for scan area
            Positioned(
              left: left,
              top: top,
              child: _buildCornerMarker(
                topLeft: true,
              ),
            ),
            Positioned(
              right: left,
              top: top,
              child: _buildCornerMarker(
                topRight: true,
              ),
            ),
            Positioned(
              left: left,
              bottom: constraints.maxHeight - top - scanAreaSize,
              child: _buildCornerMarker(
                bottomLeft: true,
              ),
            ),
            Positioned(
              right: left,
              bottom: constraints.maxHeight - top - scanAreaSize,
              child: _buildCornerMarker(
                bottomRight: true,
              ),
            ),

            // Instruction text above scan area
            Positioned(
              left: 0,
              right: 0,
              top: top - 48,
              child: const Text(
                'Arahkan kamera ke barcode',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCornerMarker({
    bool topLeft = false,
    bool topRight = false,
    bool bottomLeft = false,
    bool bottomRight = false,
  }) {
    const size = 24.0;
    const thickness = 3.0;
    const color = Colors.white;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(
          color: color,
          thickness: thickness,
          topLeft: topLeft,
          topRight: topRight,
          bottomLeft: bottomLeft,
          bottomRight: bottomRight,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BOTTOM BAR (Requirements 14.6, 14.7)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Obx(() {
        // Show "not found" message if applicable
        if (controller.errorMessage.value.isNotEmpty &&
            controller.isScanning.value) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade700,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        controller.errorMessage.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: controller.rescan,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    child: const Text('Scan Ulang'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: controller.dismiss,
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            ],
          );
        }

        // Default: show supported formats info
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Code128 • EAN-13 • QR Code',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: controller.dismiss,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                child: const Text('Batal'),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// CUSTOM PAINTER FOR CORNER MARKERS
// ═══════════════════════════════════════════════════════════════

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  _CornerPainter({
    required this.color,
    required this.thickness,
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (topLeft) {
      canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
      canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
    }
    if (topRight) {
      canvas.drawLine(Offset(size.width, 0), Offset.zero, paint);
      canvas.drawLine(
          Offset(size.width, 0), Offset(size.width, size.height), paint);
    }
    if (bottomLeft) {
      canvas.drawLine(Offset(0, size.height), Offset.zero, paint);
      canvas.drawLine(
          Offset(0, size.height), Offset(size.width, size.height), paint);
    }
    if (bottomRight) {
      canvas.drawLine(
          Offset(size.width, size.height), Offset(size.width, 0), paint);
      canvas.drawLine(
          Offset(size.width, size.height), Offset(0, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
