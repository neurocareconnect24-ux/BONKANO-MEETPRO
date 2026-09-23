import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:nb_utils/nb_utils.dart';
import '../../../network/network_utils.dart';
import '../model/medical_video_model.dart';
import '../model/comment_model.dart';
import '../../../utils/api_end_points.dart';

class DoctorVideoApis {
  static const String getVideosEndPoint = 'patient/health-videos';
  static const String uploadVideoEndPoint = 'doctor/upload-video';
  static const String deleteVideoEndPoint = 'doctor/delete-video';

  static Future<List<MedicalVideo>> getMyVideos({int page = 1, required int doctorId}) async {
    try {
      final res = await handleResponse(
        await buildHttpResponse('$getVideosEndPoint?page=$page&doctor_id=$doctorId', method: HttpMethodType.GET)
      );
      if (res['data'] is List) {
        return (res['data'] as List).map((v) => MedicalVideo.fromJson(v)).toList();
      }
      return [];
    } catch (e) {
      log('getMyVideos error: $e');
      throw e;
    }
  }

  static Future<List<CommentModel>> getVideoComments(int videoId) async {
    try {
      final res = await handleResponse(
        await buildHttpResponse('doctor/health-videos/$videoId/comments', method: HttpMethodType.GET)
      );
      if (res['data'] is List) {
        return (res['data'] as List).map((v) => CommentModel.fromJson(v)).toList();
      }
      return [];
    } catch (e) {
      log('getVideoComments error: $e');
      return [];
    }
  }

  static Future<void> postVideoComment(int videoId, String comment, int userId) async {
    try {
      final Map<String, dynamic> request = {
        'comment': comment,
        'user_id': userId,
      };
      await handleResponse(
        await buildHttpResponse('doctor/health-videos/$videoId/comments', method: HttpMethodType.POST, request: request)
      );
    } catch (e) {
      log('postVideoComment error: $e');
      throw e;
    }
  }

  static Future<void> deleteVideoComment(int commentId) async {
    try {
      await handleResponse(
        await buildHttpResponse('doctor/health-videos/comments/$commentId', method: HttpMethodType.DELETE)
      );
    } catch (e) {
      log('deleteVideoComment error: $e');
      throw e;
    }
  }

  static Future<void> deleteVideo(int id) async {
    try {
      await handleResponse(
        await buildHttpResponse('$deleteVideoEndPoint/$id', method: HttpMethodType.POST)
      );
    } catch (e) {
      log('deleteVideo error: $e');
      throw e;
    }
  }

  static Future<MedicalVideo?> uploadVideo({
    required File videoFile,
    required String title,
    required String description,
  }) async {
    try {
      final request = {
        'title': title,
        'description': description,
      };
      
      final res = await buildMultiPartResponse(
        endPoint: uploadVideoEndPoint,
        request: request,
        files: [videoFile],
        fileKey: 'video',
      );
      
      if (res['data'] != null) {
        return MedicalVideo.fromJson(res['data']);
      } else {
        return MedicalVideo.fromJson(res);
      }
    } catch (e) {
      log('uploadVideo error: $e');
      throw e;
    }
  }
}