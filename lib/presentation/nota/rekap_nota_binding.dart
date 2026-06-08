import 'package:get/get.dart';
import 'rekap_nota_controller.dart';

class RekapNotaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RekapNotaController>(() => RekapNotaController());
  }
}
