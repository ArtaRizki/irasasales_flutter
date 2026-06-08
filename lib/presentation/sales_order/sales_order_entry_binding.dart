import 'package:get/get.dart';
import 'sales_order_entry_controller.dart';

class SalesOrderEntryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalesOrderEntryController>(() => SalesOrderEntryController());
  }
}
