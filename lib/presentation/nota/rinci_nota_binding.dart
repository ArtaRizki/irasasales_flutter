import 'package:get/get.dart';
import 'rinci_nota_controller.dart';

class RinciNotaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RinciNotaController>(() => RinciNotaController());
  }
}
