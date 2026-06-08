import 'package:get/get.dart';
import 'average_purchase_controller.dart';

class AveragePurchaseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AveragePurchaseController>(() => AveragePurchaseController());
  }
}
