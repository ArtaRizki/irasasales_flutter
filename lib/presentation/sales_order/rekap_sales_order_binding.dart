import 'package:get/get.dart';
import 'rekap_sales_order_controller.dart';

class RekapSalesOrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RekapSalesOrderController>(() => RekapSalesOrderController());
  }
}
