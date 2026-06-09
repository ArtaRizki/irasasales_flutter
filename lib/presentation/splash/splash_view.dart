import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/native_fonts.dart';
import 'splash_controller.dart';

/// Splash screen matching the native Android app's startup appearance.
///
/// Displays the native logo.jpg as a centered tiled background pattern
/// (matching loginbackground.xml bitmap configuration) with the app name
/// in Adamina 34sp inside a dark CardView with 8dp corner radius.
///
/// Shows a permission error state if storage permission is denied.
///
/// Validates: Requirements 4.1, 4.2
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/logo.jpg'),
            repeat: ImageRepeat.repeat,
            alignment: Alignment.center,
          ),
        ),
        child: Center(
          child: Obx(() {
            if (controller.permissionDenied.value) {
              return _buildPermissionDenied();
            }
            return _buildSplashCard();
          }),
        ),
      ),
    );
  }

  Widget _buildSplashCard() {
    return Card(
      color: Colors.black87,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Text(
          'IRASA SALES',
          style: NativeFonts.appTitle(),
        ),
      ),
    );
  }

  Widget _buildPermissionDenied() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 32),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.folder_off,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Izin Penyimpanan Diperlukan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Aplikasi memerlukan akses ke file PenjualanDB '
              'di folder Download.\n\n'
              'Buka Settings > Apps > NEW SALES > Permissions > '
              'Files and media > Izinkan "Allow management of all files".',
              style: TextStyle(fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: controller.openPermissionSettings,
              icon: const Icon(Icons.settings),
              label: const Text('Buka Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 44),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: controller.retryPermission,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
