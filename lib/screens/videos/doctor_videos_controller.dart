import '../../../utils/app_common.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'model/medical_video_model.dart';
import 'services/video_apis.dart';
import '../../../utils/constants.dart';
import '../../../main.dart';

class DoctorVideosController extends GetxController {
  RxList<MedicalVideo> myVideos = <MedicalVideo>[].obs;
  RxBool isLoading = false.obs;
  RxInt currentPage = 1.obs;
  RxBool hasMoreData = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyVideos(isRefresh: true);
  }

  Future<void> fetchMyVideos({bool isRefresh = false}) async {
    if (isLoading.value) return;

    if (isRefresh) {
      currentPage(1);
      hasMoreData(true);
    } else {
      if (!hasMoreData.value) return;
      currentPage(currentPage.value + 1);
    }

    isLoading(true);
    try {
      final res = await DoctorVideoApis.getMyVideos(
        page: currentPage.value,
        doctorId: loginUserData.value.id,
      );
      if (isRefresh) {
        myVideos.assignAll(res);
      } else {
        myVideos.addAll(res);
      }
      if (res.isEmpty || res.length < 10) {
        hasMoreData(false);
      }
    } catch (e) {
      if (!isRefresh) currentPage(currentPage.value - 1);
      toast(e.toString());
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteVideo(int id) async {
    try {
      await DoctorVideoApis.deleteVideo(id);
      myVideos.removeWhere((v) => v.id == id);
      toast('Vidéo supprimée avec succès');
    } catch (e) {
      toast(e.toString());
    }
  }
}