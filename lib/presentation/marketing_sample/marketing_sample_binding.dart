import 'package:get/get.dart';
import 'marketing_sample_controller.dart';

class MarketingSampleBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MarketingSampleController>(() => MarketingSampleController());
  }
}
