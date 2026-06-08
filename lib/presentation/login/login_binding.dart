import 'package:get/get.dart';
import '../../data/providers/api_provider.dart';
import 'auth_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // Ensure ApiProvider is available app-wide
    Get.lazyPut<ApiProvider>(() => ApiProvider(), fenix: true);
    Get.lazyPut<AuthController>(() => AuthController());
  }
}
