import 'package:get/get.dart';
import 'competitor_controller.dart';

class CompetitorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CompetitorController>(() => CompetitorController());
  }
}
