import 'copilot_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../utils/colors.dart';
import 'copilot_controller.dart';
import 'copilot_history_screen.dart';
import '../patient/all_patient_list.dart';

class CopilotScreen extends StatelessWidget {
  CopilotScreen({Key? key}) : super(key: key);
  final CopilotController controller = Get.put(CopilotController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Copilote IA', style: boldTextStyle(size: 18, color: Colors.white)),
        backgroundColor: appColorPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Get.to(() => CopilotHistoryScreen()),
            tooltip: 'Historique des rapports',
          ),
        ],
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isAnalyzing.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: appColorPrimary),
                20.height,
                Text('L\'IA rédige le compte-rendu...', style: boldTextStyle(size: 16)),
              ],
            ),
          );
        }

        if (controller.generatedText.value.isNotEmpty) {
          return _buildReviewScreen(context);
        }

        return _buildRecordingScreen(context);
      }),
    );
  }

  Widget _buildRecordingScreen(BuildContext context) {
    return Column(
      children: [
        16.height,
        AppButton(
          width: Get.width - 32,
          text: 'Voir l\'historique des comptes-rendus',
          color: appColorPrimary.withValues(alpha: 0.1),
          textColor: appColorPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: appColorPrimary.withValues(alpha: 0.3))),
          onTap: () => Get.to(() => CopilotHistoryScreen()),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: controller.isRecording.value ? Colors.red.withOpacity(0.1) : appColorPrimary.withOpacity(0.1),
                  ),
            child: Icon(
              controller.isRecording.value ? Icons.stop : Icons.mic,
              size: 80,
              color: controller.isRecording.value ? Colors.red : appColorPrimary,
            ),
          ).onTap(() {
            if (controller.isRecording.value) {
              controller.stopRecording();
            } else {
              controller.startRecording();
            }
          }),
          30.height,
          Text(
            controller.isRecording.value ? 'Enregistrement en cours...' : 'Appuyez sur le micro pour d\u00e9marrer la consultation',
            style: boldTextStyle(size: 16, color: controller.isRecording.value ? Colors.red : textPrimaryColorGlobal),
            textAlign: TextAlign.center,
          ).paddingSymmetric(horizontal: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewScreen(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Compte-rendu g\u00e9n\u00e9r\u00e9', style: boldTextStyle(size: 18)),
          16.height,
          AppTextField(
            controller: controller.textController,
            textFieldType: TextFieldType.MULTILINE,
            maxLines: 10,
            minLines: 5,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: radius(12)),
              filled: true,
              fillColor: context.cardColor,
            ),
          ),
          24.height,
          Text('Que voulez-vous faire de ce rapport ?', style: boldTextStyle()),
          16.height,
          AppButton(
            width: Get.width,
            text: 'Copier le texte',
            color: Colors.grey.shade200,
            textColor: Colors.black,
            onTap: () {
              Clipboard.setData(ClipboardData(text: controller.textController.text));
              toast('Texte copi\u00e9 !');
            },
          ),
          
        ],
      ),
    );
  }
}