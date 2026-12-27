import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class LiveLobbyPage extends StatefulWidget {
  const LiveLobbyPage({super.key});

  @override
  State<LiveLobbyPage> createState() => _LiveLobbyPageState();
}

class _LiveLobbyPageState extends State<LiveLobbyPage> {
  bool checking = true;
  bool active = false;
  String activeTitle = '';
  String activeRoom = '';
  String status = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      checking = true;
      status = '';
    });
    await Get.find<CourseController>().getCourses();
    final courses = Get.find<CourseController>().courses;
    final liveCourses = courses
        .where(
          (course) =>
              course.isLive ||
              (course.activeRoom?.isNotEmpty ?? false) ||
              (course.liveUrl?.isNotEmpty ?? false),
        )
        .toList();

    if (!mounted) return;
    if (liveCourses.isEmpty) {
      setState(() {
        active = false;
        checking = false;
        status = 'No classes today';
      });
      return;
    }

    final course = liveCourses.first;
    final room = course.activeRoom?.isNotEmpty == true
        ? course.activeRoom!
        : 'course-${course.id}';
    const storage = FlutterSecureStorage();
    final userId = await storage.read(key: 'user_id');
    if (userId == null || userId.isEmpty) {
      if (!mounted) return;
      setState(() {
        active = false;
        checking = false;
        status = 'Class has ended';
      });
      return;
    }

    final controller = Get.find<CourseController>();
    await controller.generateLiveKitToken(roomName: room);
    if (!mounted) return;
    final token = controller.liveKitToken.value;
    final validToken =
        token != null && token.token.isNotEmpty && token.livekitUrl.isNotEmpty;
    setState(() {
      active = validToken;
      activeTitle = course.title;
      activeRoom = room;
      checking = false;
      status = validToken ? '' : 'Class has ended';
    });
  }

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Live Classes',
      content: checking
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          : active
          ? Padding(padding: const EdgeInsets.all(24), child: _activeCard())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _statusCard(
                    icon: Icons.event_busy_rounded,
                    title: status,
                    description: status == 'No classes today'
                        ? 'There are no live class sessions scheduled for today.'
                        : 'Today’s scheduled live class session is unavailable.',
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh Status'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _activeCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderBlue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live now',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            activeTitle,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(
              AppRoutes.liveClass,
              arguments: {
                'title': activeTitle,
                'roomName': activeRoom,
                'role': 'student',
              },
            ),
            icon: const Icon(Icons.play_circle_fill),
            label: const Text('Join Live Class'),
          ),
        ],
      ),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderBlue),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
