import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nb_utils/nb_utils.dart';
import 'copilot_history_model.dart';
import '../../configs.dart';
import '../../network/network_utils.dart';

class CopilotHistoryController extends GetxController {
  RxList<CopilotReportItem> reports = <CopilotReportItem>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReports();
  }

  Future<void> fetchReports() async {
    isLoading.value = true;
    try {
      final url = Uri.parse('${BASE_URL}copilot/reports');
      final headers = buildHeaderTokens();
      
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          final list = (data['data'] as List)
              .map((item) => CopilotReportItem.fromJson(item))
              .toList();
          reports.assignAll(list);
        } else {
          toast(data['message'] ?? 'Erreur lors de la récupération des rapports');
        }
      } else {
        toast('Erreur r\u00e9seau (${response.statusCode})');
      }
    } catch (e) {
      toast('Erreur: \$e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteReport(int id) async {
    try {
      final url = Uri.parse('${BASE_URL}copilot/reports/\$id');
      final headers = buildHeaderTokens();
      
      final response = await http.delete(url, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          reports.removeWhere((element) => element.id == id);
          toast(data['message'] ?? 'Rapport supprim\u00e9');
        } else {
          toast(data['message'] ?? 'Erreur lors de la suppression');
        }
      } else {
        toast('Erreur r\u00e9seau (${response.statusCode})');
      }
    } catch (e) {
      toast('Erreur: \$e');
    }
  }
}
