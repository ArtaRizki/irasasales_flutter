import 'package:get/get.dart';
import 'route_time_controller.dart';

class RouteTimeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RouteTimeController>(() => RouteTimeController());
  }
}
