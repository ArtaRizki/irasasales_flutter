import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/routes.dart';

/// Controller for the main Dashboard/Menu screen.
class DashboardController extends GetxController {
  final salesName = ''.obs;
  final salesKel = ''.obs;
  final salesCabang = ''.obs;
  final tanggal = ''.obs;
  final kendaraan = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    salesName.value = prefs.getString('sales_name') ?? '';
    salesKel.value = prefs.getString('sales_kel') ?? '';
    salesCabang.value = prefs.getString('sales_cabang') ?? '';
    tanggal.value = prefs.getString('tanggal') ?? '';
    kendaraan.value = prefs.getString('kendaraan') ?? '';
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Get.offAllNamed(AppRoutes.login);
  }
}
