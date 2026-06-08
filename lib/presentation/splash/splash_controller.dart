import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/routes.dart';

class SplashController extends GetxController {
  static const _splashDuration = Duration(seconds: 2);

  @override
  void onInit() {
    super.onInit();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(_splashDuration);
    final destination = await _determineDestination();
    Get.offAllNamed(destination);
  }

  Future<String> _determineDestination() async {
    final prefs = await SharedPreferences.getInstance();
    final serverAddress = prefs.getString('server_address') ?? '';
    final serverPort = prefs.getString('server_port') ?? '';

    // If no server connection is configured, go to settings first
    if (serverAddress.isEmpty || serverPort.isEmpty) {
      return AppRoutes.settings;
    }
    return AppRoutes.login;
  }
}
