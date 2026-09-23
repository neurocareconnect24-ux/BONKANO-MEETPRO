import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../../utils/colors.dart';
import '../../../utils/app_common.dart';
import '../model/medical_video_model.dart';
import '../model/comment_model.dart';
import '../services/video_apis.dart';

class CommentsBottomSheet extends StatefulWidget {
  final MedicalVideo video;
  const CommentsBottomSheet({Key? key, required this.video}) : super(key: key);

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  List<CommentModel> comments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchComments();
  }

  Future<void> _fetchComments() async {
    setState(() => isLoading = true);
    final list = await DoctorVideoApis.getVideoComments(widget.video.id);
    if (mounted) {
      setState(() {
        comments = list;
        isLoading = false;
      });
    }
  }

  Future<void> _postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    hideKeyboard(context);
    _commentController.clear();
    
    await DoctorVideoApis.postVideoComment(
      widget.video.id, 
      text, 
      loginUserData.value.id.toInt()
    );
    
    _fetchComments();
  }

  Future<void> _deleteComment(int commentId) async {
    showConfirmDialogCustom(
      context,
      title: 'Supprimer ce commentaire ?',
      primaryColor: Colors.red,
      onAccept: (c) async {
        await DoctorVideoApis.deleteVideoComment(commentId);
        _fetchComments();
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Commentaires', style: boldTextStyle(size: 16)),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                )
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : comments.isEmpty
                    ? Center(child: Text("Aucun commentaire pour l'instant", style: secondaryTextStyle()))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        itemCount: comments.length,
                        itemBuilder: (context, index) {
                          final c = comments[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundImage: NetworkImage(c.userImage.isNotEmpty ? c.userImage : 'https://via.placeholder.com/150'),
                              ),
                              10.width,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            c.userName, 
                                            style: boldTextStyle(size: 13, color: c.userType == 'doctor' ? appColorPrimary : textPrimaryColorGlobal)
                                          ),
                                        ),
                                        if (c.userType == 'doctor')
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: appColorPrimary,
                                              borderRadius: BorderRadius.circular(4)
                                            ),
                                            child: Text('Praticien', style: boldTextStyle(size: 8, color: Colors.white)),
                                          ).paddingRight(8),
                                        InkWell(
                                          onTap: () => _deleteComment(c.id),
                                          child: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                        )
                                      ],
                                    ),
                                    4.height,
                                    Text(c.comment, style: primaryTextStyle(size: 14)),
                                    10.height,
                                  ],
                                ),
                              )
                            ],
                          ).paddingBottom(10);
                        },
                      ),
          ),
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 10,
              bottom: Get.height * 0.02 + MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: defaultBoxShadow(blurRadius: 5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: 'Écrire une réponse...',
                      hintStyle: secondaryTextStyle(),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.grey.withValues(alpha: 0.1),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    ),
                  ),
                ),
                10.width,
                IconButton(
                  icon: const Icon(Icons.send, color: appColorPrimary),
                  onPressed: _postComment,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
