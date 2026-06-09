import 'package:get/get.dart';

import 'lembar_kelilingan_controller.dart';

class LembarKelilinganBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LembarKelilinganController>(
        () => LembarKelilinganController());
  }
}
