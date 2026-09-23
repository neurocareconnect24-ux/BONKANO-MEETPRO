import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../components/app_scaffold.dart';
import '../../../utils/colors.dart';
import '../../../utils/common_base.dart';
import 'services/video_apis.dart';

class AddVideoScreen extends StatefulWidget {
  @override
  State<AddVideoScreen> createState() => _AddVideoScreenState();
}

class _AddVideoScreenState extends State<AddVideoScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController titleCont = TextEditingController();
  TextEditingController descCont = TextEditingController();
  
  File? selectedVideo;
  bool isLoading = false;

  Future<void> pickVideo() async {
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        selectedVideo = File(video.path);
      });
    }
  }

  Future<void> uploadVideo() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedVideo == null) {
      toast('Veuillez sélectionner une vidéo');
      return;
    }

    setState(() => isLoading = true);
    try {
      await DoctorVideoApis.uploadVideo(
        videoFile: selectedVideo!,
        title: titleCont.text,
        description: descCont.text,
      );
      toast('Vidéo publiée avec succès !');
      Get.back(result: true);
    } catch (e) {
      toast(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldNew(
      appBartitleText: 'Publier un conseil vidéo',
      isLoading: isLoading.obs,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Titre de la vidéo', style: boldTextStyle()),
              8.height,
              AppTextField(
                controller: titleCont,
                textFieldType: TextFieldType.NAME,
                decoration: inputDecoration(context, hintText: 'Ex: 3 astuces pour mieux dormir'),
              ),
              16.height,
              Text('Description', style: boldTextStyle()),
              8.height,
              AppTextField(
                controller: descCont,
                textFieldType: TextFieldType.MULTILINE,
                minLines: 4,
                decoration: inputDecoration(context, hintText: 'Donnez plus de détails sur votre conseil...'),
              ),
              24.height,
              Text('Fichier vidéo', style: boldTextStyle()),
              8.height,
              Container(
                width: double.infinity,
                height: 150,
                decoration: boxDecorationDefault(color: context.cardColor, border: Border.all(color: appColorPrimary)),
                child: selectedVideo == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.video_library, size: 40, color: appColorPrimary),
                          8.height,
                          Text('Sélectionner une vidéo MP4', style: secondaryTextStyle()),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, size: 40, color: Colors.green),
                          8.height,
                          Text('Vidéo sélectionnée', style: boldTextStyle(color: Colors.green)),
                          Text(selectedVideo!.path.split('/').last, style: secondaryTextStyle(), maxLines: 1),
                        ],
                      ),
              ).onTap(() => pickVideo()),
              32.height,
              AppButton(
                width: double.infinity,
                text: 'Publier la vidéo',
                color: appColorPrimary,
                textStyle: boldTextStyle(color: Colors.white),
                onTap: () => uploadVideo(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}