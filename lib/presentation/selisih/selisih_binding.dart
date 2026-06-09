import 'package:get/get.dart';

import 'selisih_controller.dart';

class SelisihBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SelisihController>(() => SelisihController());
  }
}
