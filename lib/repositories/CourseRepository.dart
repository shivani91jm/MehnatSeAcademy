import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/models/course/LiveKitTokenResponse.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/models/course/StartEgressResponse.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/models/ApiResponse.dart';
import '../network/api_client.dart';

class CourseRepository {
  Future<ApiResponse<List<Course>>> getCourses() async {
    if (DemoMode.enabled) {
      return ApiResponse<List<Course>>(statusCode: 200, success: true, message: 'Demo courses loaded', data: DemoMode.courses);
    }
    return await ApiClient.get<List<Course>>(
      ApiConfig.getcourse,
      fromJson: (json) {
        dynamic list = json;
        if (json is Map<String, dynamic>) {
          for (final key in const ['data', 'courses', 'result', 'items']) {
            if (json[key] is List) {
              list = json[key];
              break;
            }
          }
          if (list is Map && list['courses'] is List) {
            list = list['courses'];
          }
        }
        if (list is! List) return <Course>[];
        return list
            .whereType<Map>()
            .map<Course>(
              (item) => Course.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();
      },
    );
  }

  Future<ApiResponse<CourseDetailsResponse>> getCourseDetails({
    required int courseId,
    required int userId,
  }) async {
    return await ApiClient.post(
      ApiConfig.coursedetailsUrl,
      body: {'course_id': courseId.toString(), 'user_id': userId.toString()},
      fromJson: (Map<String, dynamic> json) {
        return CourseDetailsResponse.fromJson(json);
      },
    );
  }

  Future<ApiResponse<MyCourse>> getMyCourselist({required int userId}) async {
    return await ApiClient.post(
      ApiConfig.mycourselistUrl,
      body: {'user_id': userId.toString()},
      fromJson: (Map<String, dynamic> json) {
        return MyCourse.fromJson(json);
      },
    );
  }

  Future<ApiResponse<LiveKitTokenResponse>> generateToken({
    required int userId,
    required String roomName,
  }) async {
    return await ApiClient.post(
      ApiConfig.livekitUrl,
      body: {'user_id': userId.toString(), 'room_name': roomName},
      fromJson: (Map<String, dynamic> json) {
        return LiveKitTokenResponse.fromJson(json);
      },
    );
  }

  Future<ApiResponse<StartEgressResponse>> startEgress({
    required int userId,
    required String roomName,
    required String course_id,
    required String section_id,
    required String lecture_id,
    required String title,
  }) async {
    return await ApiClient.post(
      ApiConfig.startEgressUrl,
      body: {
        'user_id': userId.toString(),
        'room_name': roomName,
        "course_id": course_id,
        "section_id": section_id,
        "lecture_id": lecture_id,

        "title": title,
      },
      fromJson: (Map<String, dynamic> json) {
        return StartEgressResponse.fromJson(json);
      },
    );
  }

  Future<ApiResponse<StartEgressResponse>> stopEgress({
    required String egressId,
  }) async {
    return await ApiClient.post(
      ApiConfig.stopEgressUrl,
      body: {'egress_id': egressId},
      fromJson: (Map<String, dynamic> json) {
        return StartEgressResponse.fromJson(json);
      },
    );
  }
}
