import 'package:get/get.dart';
import 'stock_loading_controller.dart';

class StockLoadingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StockLoadingController>(() => StockLoadingController());
  }
}
