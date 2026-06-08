import 'package:get/get.dart';
import 'pkb_controller.dart';

class PkbBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PkbController>(() => PkbController());
  }
}
