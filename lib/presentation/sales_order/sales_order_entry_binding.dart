import 'package:get/get.dart';
import 'sales_order_entry_controller.dart';
import 'payment_bottom_sheet_controller.dart';

class SalesOrderEntryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalesOrderEntryController>(() => SalesOrderEntryController());
    Get.lazyPut<PaymentBottomSheetController>(() => PaymentBottomSheetController());
  }
}
