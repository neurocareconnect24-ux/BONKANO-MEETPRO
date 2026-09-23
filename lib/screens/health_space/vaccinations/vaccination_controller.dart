import '../health_space_locale.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../api/health_apis.dart';
import '../../../main.dart';
import '../health_space_controller.dart';
import '../model/health_models.dart';

class VaccinationController extends GetxController {
  int? patientId;
  RxBool isLoading = false.obs;
  RxBool hasError = false.obs;
  RxString errorMessage = ''.obs;
  RxList<VaccinationData> list = <VaccinationData>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is int) {
      patientId = Get.arguments;
    }
    loadData();
  }

  Future<void> loadData() async {
    isLoading(true);
    hasError(false);
    errorMessage('');
    try {
      list(await HealthServiceApis.getVaccinations(patientId: patientId));
    } catch (e) {
      log('Vaccination loadData Error: $e');
      hasError(true);
      errorMessage(getHealthLocale('somethingWentWrong'));
    }
    isLoading(false);
  }

  Future<void> saveItem(Map<String, dynamic> request) async {
    isLoading(true);
    try {
      await HealthServiceApis.saveVaccination(request: request, patientId: patientId);
      toast(getHealthLocale('savedSuccessfully'));
      await loadData();
      _refreshParent();
      Get.back();
    } catch (e) {
      log('Vaccination saveItem Error: $e');
      toast(getHealthLocale('somethingWentWrong'));
    }
    isLoading(false);
  }

  Future<void> deleteItem(int id) async {
    isLoading(true);
    try {
      await HealthServiceApis.deleteVaccination(id: id);
      toast(getHealthLocale('deletedSuccessfully'));
      await loadData();
      _refreshParent();
    } catch (e) {
      log('Vaccination deleteItem Error: $e');
      toast(getHealthLocale('somethingWentWrong'));
    }
    isLoading(false);
  }

  void _refreshParent() {
    try {
      Get.find<HealthSpaceController>().loadVaccinations();
    } catch (_) {}
  }
}
