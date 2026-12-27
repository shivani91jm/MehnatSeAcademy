import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';

import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/models/course/LiveKitTokenResponse.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/models/course/StartEgressResponse.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CourseController extends GetxController {
  final CourseRepository repository;

  CourseController({required this.repository});

  // ============================================================
  // STATE
  // ============================================================

  final RxList<Course> courses = <Course>[].obs;

  final Rxn<CourseDetailsResponse> courseDetails = Rxn<CourseDetailsResponse>();

  final RxBool isLoading = false.obs;

  final RxBool isLoadingDetials = false.obs;

  final RxString errorMessage = "".obs;

  final RxString errordetailMessage = "".obs;

  // ============================================================
  // LIVEKIT STATE
  // ============================================================

  final Rxn<LiveKitTokenResponse> liveKitToken = Rxn<LiveKitTokenResponse>();

  final RxBool isLiveKitLoading = false.obs;

  final RxString liveKitError = "".obs;

  final RxString liveKitRole = 'student'.obs;
  final RxBool liveKitCanPublish = true.obs;
  final RxBool liveKitCanPublishData = true.obs;
  final RxBool liveKitCanSubscribe = true.obs;

  // ============================================================
  // EGRESS / RECORDING STATE
  // ============================================================

  final Rxn<StartEgressResponse> egressResponse = Rxn<StartEgressResponse>();

  final RxBool isRecordingLoading = false.obs;

  final RxBool isRecording = false.obs;

  final RxString egressError = "".obs;

  String? egressId;
  @override
  void onInit() {
    super.onInit();

    getCourses();
  }

  // ============================================================
  // GET COURSES
  // ============================================================

  Future<void> getCourses() async {
    isLoading.value = true;
    try {
      errorMessage.value = "";

      final response = await repository.getCourses();

      print("rrrrtrtr ${response.data}");

      if (response.success && (response.data?.isNotEmpty ?? false)) {
        courses.value = response.data!;
      } else {
        courses.clear();
        errorMessage.value = "";
      }
    } catch (e) {
      courses.clear();
      errorMessage.value = "";
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // MY COURSES
  // ============================================================

  final RxList<PurchaseCourses> myCourses = <PurchaseCourses>[].obs;

  Future<void> getMyCourses() async {
    if (DemoMode.enabled) {
      myCourses.assignAll([
        PurchaseCourses(id: 101, title: 'Complete Flutter & Dart Development', description: 'Cross-platform app development', image: DemoMode.courses[0].image, price: 499, purchaseStatus: 'demo_enrolled', enrolled: true, expired: false, remainingDays: 320),
        PurchaseCourses(id: 102, title: 'Physics Foundation & Problem Solving', description: 'Concepts and numericals', image: DemoMode.courses[1].image, price: 399, purchaseStatus: 'demo_enrolled', enrolled: true, expired: false, remainingDays: 275),
      ]);
      errorMessage.value = '';
      isLoading.value = false;
      return;
    }
    try {
      const storage = FlutterSecureStorage();
      final userid = await storage.read(key: 'user_id');

      if (userid == null || userid.isEmpty) {
        errorMessage.value = "User ID not found";

        return;
      }

      final response = await repository.getMyCourselist(
        userId: int.parse(userid),
      );

      if (response.success && response.data != null) {
        print(
          "My Course Response: "
          "${response.data}",
        );

        myCourses.clear();

        myCourses.value = response.data!.courses!;
      } else {
        myCourses.clear();

        errorMessage.value = response.message.isNotEmpty
            ? response.message
            : "No purchased courses found";
      }
    } catch (e) {
      print("getMyCourses Error: $e");

      myCourses.clear();

      errorMessage.value = "Something went wrong";
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // REFRESH COURSES
  // ============================================================

  Future<void> refreshCourses() async {
    await getCourses();
  }

  // ============================================================
  // COURSE DETAILS
  // ============================================================

  Future<void> getCourseDetails({
    required int courseId,
    required int userId,
  }) async {
    if (DemoMode.enabled) {
      final course = DemoMode.courses.firstWhere((c) => c.id == courseId, orElse: () => DemoMode.courses.first);
      courseDetails.value = CourseDetailsResponse(success: true, course: CourseDetails(
        id: course.id, title: course.title, description: course.fullDescription,
        thumbnail: course.image, price: course.price, enrolled: true, expired: false,
        sections: [
          CourseSection(id: 1, title: 'Getting Started', lectures: [Lecture(id: 1, title: 'Welcome to the course', duration: 480, completed: true, videoUrl: ''), Lecture(id: 2, title: 'Core concepts and roadmap', duration: 900, completed: false, videoUrl: '')]),
          CourseSection(id: 2, title: 'Practice and Revision', lectures: [Lecture(id: 3, title: 'Guided practice session', duration: 1200, completed: false, videoUrl: '')]),
        ],
      ));
      isLoadingDetials.value = false;
      errordetailMessage.value = '';
      return;
    }
    try {
      isLoadingDetials.value = true;

      errordetailMessage.value = '';

      final response = await repository.getCourseDetails(
        courseId: courseId,
        userId: userId,
      );

      if (response.success && response.data != null) {
        courseDetails.value = response.data;
      } else {
        errordetailMessage.value = response.message.isNotEmpty
            ? response.message
            : 'Course details not found';
      }
    } catch (e) {
      errordetailMessage.value = e.toString();
    } finally {
      isLoadingDetials.value = false;
    }
  }

  // ============================================================
  // GENERATE LIVEKIT TOKEN
  // ============================================================

  Future<void> generateLiveKitToken({required String roomName}) async {
    try {
      isLiveKitLoading.value = true;

      liveKitError.value = "";

      liveKitToken.value = null;

      // ========================================================
      // GET USER ID
      // ========================================================

      const storage = FlutterSecureStorage();
      final userIdString = await storage.read(key: 'user_id');

      if (userIdString == null || userIdString.isEmpty) {
        liveKitError.value = "User ID not found";

        return;
      }

      final userId = int.tryParse(userIdString);

      if (userId == null) {
        liveKitError.value = "Invalid user ID";

        return;
      }

      // ========================================================
      // API
      // ========================================================

      final response = await repository.generateToken(
        userId: userId,
        roomName: roomName,
      );

      if (response.success && response.data != null) {
        liveKitToken.value = response.data;
        liveKitRole.value = response.data!.role;
        liveKitCanPublish.value = response.data!.canPublish;
        liveKitCanPublishData.value = response.data!.canPublishData;
        liveKitCanSubscribe.value = response.data!.canSubscribe;

        print("====================================");

        print("LIVEKIT TOKEN GENERATED");

        print(
          "Room: "
          "${response.data!.roomName}",
        );

        print(
          "LiveKit URL: "
          "${response.data!.livekitUrl}",
        );

        print(
          "User: "
          "${response.data!.user?.name}",
        );

        print("====================================");
      } else {
        liveKitError.value = response.message.isNotEmpty
            ? response.message
            : "Unable to generate LiveKit token";
      }
    } catch (e) {
      print("generateLiveKitToken Error: $e");

      liveKitError.value = "Something went wrong";
    } finally {
      isLiveKitLoading.value = false;
    }
  }

  // ============================================================
  // START RECORDING
  // ============================================================

  Future<bool> startRecording({
    required String roomName,
    required int userId,
    required int courseId,
    required int sectionId,
    required int lectureId,
    required String title,
  }) async {
    try {
      isRecordingLoading.value = true;

      egressError.value = "";

      // ========================================================
      // GET USER ID
      // ========================================================

      const storage = FlutterSecureStorage();
      final userIdString = await storage.read(key: 'user_id');

      if (userIdString == null || userIdString.isEmpty) {
        egressError.value = "User ID not found";

        return false;
      }

      final userId = int.tryParse(userIdString);

      if (userId == null) {
        egressError.value = "Invalid user ID";

        return false;
      }

      // ========================================================
      // START EGRESS API
      // ========================================================

      print("====================================");

      print("STARTING RECORDING");

      print("User ID: $userId");

      print("Room Name: $roomName");

      print("====================================");

      final response = await repository.startEgress(
        userId: userId,
        roomName: roomName,
        course_id: courseId.toString(),
        section_id: sectionId.toString(),
        lecture_id: lectureId.toString(),
        title: title,
      );

      // ========================================================
      // SUCCESS
      // ========================================================

      if (response.success && response.data != null) {
        egressResponse.value = response.data;

        egressId = response.data!.egressId;

        isRecording.value = true;

        print("====================================");

        print("RECORDING STARTED");

        print("Egress ID: $egressId");

        print(
          "Room: "
          "${response.data!.roomName}",
        );

        print(
          "Status: "
          "${response.data!.status}",
        );

        print(
          "Recording Path: "
          "${response.data!.recordingPath}",
        );

        print("====================================");

        return true;
      }

      // ========================================================
      // API ERROR
      // ========================================================

      egressError.value = response.message.isNotEmpty
          ? response.message
          : "Unable to start recording";

      print(
        "START RECORDING ERROR: "
        "${egressError.value}",
      );

      return false;
    } catch (e) {
      print("startRecording Error: $e");

      egressError.value = e.toString();

      return false;
    } finally {
      isRecordingLoading.value = false;
    }
  }

  // ============================================================
  // RESET RECORDING STATE
  // ============================================================

  void resetRecordingState() {
    egressResponse.value = null;

    egressId = null;

    isRecording.value = false;

    isRecordingLoading.value = false;

    egressError.value = "";
  }

  // ============================================================
  // STOP RECORDING
  // ============================================================

  Future<bool> stopRecording() async {
    try {
      if (egressId == null || egressId!.isEmpty) {
        egressError.value = "Egress ID not found";

        return false;
      }

      isRecordingLoading.value = true;

      egressError.value = "";

      print("====================================");
      print("STOPPING RECORDING");
      print("Egress ID: $egressId");
      print("====================================");

      final response = await repository.stopEgress(egressId: egressId!);

      if (response.success) {
        print("====================================");
        print("RECORDING STOP REQUEST SUCCESS");
        print("====================================");

        isRecording.value = false;

        egressId = null;

        egressResponse.value = null;

        return true;
      } else {
        egressError.value = response.message.isNotEmpty
            ? response.message
            : "Unable to stop recording";

        print("STOP RECORDING ERROR: ${egressError.value}");

        return false;
      }
    } catch (e) {
      egressError.value = e.toString();

      print("STOP EGRESS ERROR: $e");

      return false;
    } finally {
      isRecordingLoading.value = false;
    }
  }
}
