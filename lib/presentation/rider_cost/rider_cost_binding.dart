import 'package:get/get.dart';
import 'rider_cost_controller.dart';

class RiderCostBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RiderCostController>(() => RiderCostController());
  }
}
