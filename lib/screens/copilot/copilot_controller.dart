import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../configs.dart';
import '../../../network/network_utils.dart';
import 'copilot_service.dart';
import '../patient/all_patient_list.dart';

class CopilotController extends GetxController {
  final record = AudioRecorder();
  RxBool isRecording = false.obs;
  RxBool isAnalyzing = false.obs;
  RxString generatedText = "".obs;
  String? audioPath;

  TextEditingController textController = TextEditingController();

  @override
  void onClose() {
    record.dispose();
    super.onClose();
  }

  Future<void> startRecording() async {
    try {
      if (await record.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        audioPath = '${dir.path}/consultation_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await record.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: audioPath!);
        isRecording(true);
        generatedText("");
      } else {
        toast("Permission micro refus\u00e9e");
      }
    } catch (e) {
      toast('Erreur micro: $e');
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await record.stop();
      isRecording(false);
      if (path != null) {
        audioPath = path;
        await sendAudioToBackend(File(path));
      }
    } catch (e) {
      toast('Erreur stop: $e');
    }
  }

  Future<void> sendAudioToBackend(File audioFile) async {
    isAnalyzing(true);
    try {
      final uri = Uri.parse('${BASE_URL}copilot/analyze');
      var request = http.MultipartRequest('POST', uri);
      
      var headers = buildHeaderTokens();
      request.headers.addAll(headers);
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'audio_file',
          audioFile.path,
        )
      );

      // Optional fields could be added here if needed in the future
      // request.fields['specialty'] = 'Neurologie et Sant\u00e9 Mentale';

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(responseData);
        if (jsonResponse['status'] == true && jsonResponse['report_text'] != null) {
          String text = jsonResponse['report_text'];
          generatedText(text);
          textController.text = text;
        } else {
          toast(jsonResponse['message'] ?? 'Erreur d\'analyse (statut false)');
        }
      } else {
        toast('Erreur Serveur: ${response.statusCode}');
        log('API Error: $responseData');
      }
    } catch (e) {
      toast('Erreur r\u00e9seau ou analyse: $e');
      log('Copilot API Exception: $e');
    } finally {
      isAnalyzing(false);
    }
  }
}