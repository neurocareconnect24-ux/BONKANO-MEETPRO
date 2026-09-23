import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'copilot_history_controller.dart';
import 'copilot_history_model.dart';
import '../../utils/colors.dart';

class CopilotHistoryScreen extends StatelessWidget {
  CopilotHistoryScreen({Key? key}) : super(key: key);

  final CopilotHistoryController controller = Get.put(CopilotHistoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Historique Copilote', style: boldTextStyle(size: 18, color: Colors.white)),
        backgroundColor: appColorPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.reports.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: appColorPrimary));
        }
        
        if (controller.reports.isEmpty) {
          return Center(
            child: Text(
              'Aucun compte-rendu g\u00e9n\u00e9r\u00e9.',
              style: secondaryTextStyle(size: 16),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchReports,
          color: appColorPrimary,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.reports.length,
            separatorBuilder: (context, index) => 16.height,
            itemBuilder: (context, index) {
              final report = controller.reports[index];
              return _buildReportCard(context, report);
            },
          ),
        );
      }),
    );
  }

  Widget _buildReportCard(BuildContext context, CopilotReportItem report) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showReportDetails(context, report),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(report.formattedDate, style: secondaryTextStyle(size: 12)),
                    InkWell(
                      onTap: () {
                        showConfirmDialogCustom(
                          context,
                          title: 'Supprimer ce rapport ?',
                          dialogType: DialogType.DELETE,
                          onAccept: (c) {
                            controller.deleteReport(report.id);
                          },
                        );
                      },
                      child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    ),
                  ],
                ),
                8.height,
                Text(
                  report.title,
                  style: boldTextStyle(size: 16),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (report.specialty.isNotEmpty) ...[
                  4.height,
                  Text(report.specialty, style: primaryTextStyle(size: 14, color: appColorPrimary)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showReportDetails(BuildContext context, CopilotReportItem report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: Get.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: appColorPrimary.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        report.title,
                        style: boldTextStyle(size: 16),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    report.reportText,
                    style: primaryTextStyle(size: 14),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  width: Get.width,
                  text: 'Copier le texte',
                  color: appColorPrimary,
                  textColor: Colors.white,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: report.reportText));
                    toast('Texte copi\u00e9 !');
                    Get.back();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
