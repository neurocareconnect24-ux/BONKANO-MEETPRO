import 'model/medical_video_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../components/app_scaffold.dart';
import '../../../utils/colors.dart';
import 'doctor_videos_controller.dart';
import 'add_video_screen.dart';
import 'components/comments_bottom_sheet.dart';

class DoctorVideosScreen extends StatelessWidget {
  DoctorVideosScreen({super.key});

  final DoctorVideosController videosController = Get.put(DoctorVideosController());

  @override
  Widget build(BuildContext context) {
    return AppScaffoldNew(
      appBartitleText: 'Mes conseils vidéos',
      body: Obx(() {
        if (videosController.isLoading.value && videosController.myVideos.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: appColorPrimary));
        }

        if (videosController.myVideos.isEmpty) {
          return Center(
            child: Text(
              'Vous n\'avez encore publié aucune vidéo',
              style: boldTextStyle(color: Colors.grey),
            ),
          );
        }

        return AnimatedScrollView(
          padding: const EdgeInsets.only(bottom: 80, top: 16),
          onNextPage: () => videosController.fetchMyVideos(),
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: videosController.myVideos.map((MedicalVideo video) {
                return InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => SizedBox(
                        height: Get.height * 0.75,
                        child: CommentsBottomSheet(video: video),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2 - 24,
                    decoration: boxDecorationDefault(color: context.cardColor),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade800,
                                borderRadius: radiusOnly(topLeft: 8, topRight: 8),
                              ),
                              child: const Icon(Icons.play_circle_outline, color: Colors.white, size: 40),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: boxDecorationDefault(color: Colors.red, shape: BoxShape.circle),
                                child: const Icon(Icons.delete, color: Colors.white, size: 16),
                              ).onTap(() {
                                showConfirmDialogCustom(
                                  context,
                                  onAccept: (c) => videosController.deleteVideo(video.id),
                                  title: 'Voulez-vous supprimer cette vidÃ©o ?',
                                  primaryColor: Colors.red,
                                );
                              }),
                            ),
                          ],
                        ),
                        8.height,
                        Text(video.title, style: boldTextStyle(), maxLines: 2, overflow: TextOverflow.ellipsis).paddingSymmetric(horizontal: 8),
                        4.height,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.remove_red_eye, size: 14, color: textSecondaryColorGlobal),
                                4.width,
                                Text(video.viewsCount.toString(), style: secondaryTextStyle()),
                                12.width,
                                const Icon(Icons.favorite, size: 14, color: Colors.redAccent),
                                4.width,
                                Text(video.likesCount.toString(), style: secondaryTextStyle()),
                                12.width,
                                const Icon(Icons.comment, size: 14, color: appColorPrimary),
                                4.width,
                                Text(video.commentsCount.toString(), style: secondaryTextStyle()),
                              ],
                            ),
                          ],
                        ).paddingSymmetric(horizontal: 8, vertical: 8),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ).paddingSymmetric(horizontal: 16),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => AddVideoScreen())?.then((value) {
            if (value == true) {
              videosController.fetchMyVideos(isRefresh: true);
            }
          });
        },
        backgroundColor: appColorPrimary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}