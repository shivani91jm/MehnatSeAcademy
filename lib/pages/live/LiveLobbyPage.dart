import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';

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
  String activeRole = 'student';
  int activeCourseId = 0;
  List<CourseSection> activeSections = [];
  String status = '';

  static const navy = Color(0xff092b70);
  static const blue = Color(0xff086fe8);
  static const slate = Color(0xff496481);

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {
      checking = true;
      status = '';
    });

    final courseController = Get.find<CourseController>();
    await courseController.getCourses();
    final courses = courseController.courses;
    final liveCourses = courses
        .where((course) =>
            course.isLive && (course.activeRoom?.trim().isNotEmpty ?? false))
        .toList();

    if (!mounted) return;
    if (liveCourses.isEmpty) {
      setState(() {
        active = false;
        checking = false;
        status = courseController.errorMessage.value.isNotEmpty
            ? courseController.errorMessage.value
            : 'No live classes available';
      });
      return;
    }

    final course = liveCourses.first;
    final room = course.activeRoom!.trim();
    final authenticated = await AuthRepository().isLoggedIn();

    if (!authenticated) {
      if (!mounted) return;
      setState(() {
        active = false;
        checking = false;
        status = 'Sign in to join live classes';
      });
      return;
    }

    final controller = Get.find<CourseController>();
    await controller.generateLiveKitToken(roomName: room);
    if (!mounted) return;
    final token = controller.liveKitToken.value;
    final validToken =
        token != null && token.token.isNotEmpty && token.livekitUrl.isNotEmpty;

    final role = token?.role.toLowerCase() == 'teacher' ? 'teacher' : 'student';
    List<CourseSection> sections = [];
    if (validToken && role == 'teacher' && (token?.user?.id ?? 0) > 0) {
      await controller.getCourseDetails(
        courseId: course.id,
        userId: token!.user!.id,
      );
      sections = controller.courseDetails.value?.course.sections ?? [];
    }
    if (!mounted) return;
    setState(() {
      active = validToken;
      activeTitle = course.title;
      activeRoom = room;
      activeRole = role;
      activeCourseId = course.id;
      activeSections = sections;
      checking = false;
      status = validToken ? '' : controller.liveKitError.value.isNotEmpty
          ? controller.liveKitError.value
          : 'The live session is currently unavailable';
    });
  }

  Future<void> _openLiveClass() async {
    if (activeRole != 'teacher') {
      await Get.toNamed(AppRoutes.liveClass, arguments: {
        'title': activeTitle,
        'roomName': activeRoom,
        'role': 'student',
      });
      return;
    }
    if (activeSections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No course lectures are available to attach this live recording.')),
      );
      return;
    }
    final selection = await showDialog<Map<String, int>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Choose the lecture for this live class'),
        content: SizedBox(
          width: 460,
          height: 420,
          child: ListView(
            children: [
              for (final section in activeSections)
                ExpansionTile(
                  initiallyExpanded: activeSections.length == 1,
                  title: Text(section.title),
                  children: [
                    for (final lecture in section.lectures)
                      ListTile(
                        leading: const Icon(Icons.play_circle_outline_rounded),
                        title: Text(lecture.title ?? 'Untitled lecture'),
                        onTap: lecture.id == null || lecture.id! <= 0
                            ? null
                            : () => Navigator.of(dialogContext).pop({
                                  'sectionId': section.id,
                                  'lectureId': lecture.id!,
                                }),
                      ),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (selection == null || !mounted) return;
    await Get.toNamed(AppRoutes.liveClass, arguments: {
      'title': activeTitle,
      'roomName': activeRoom,
      'role': 'teacher',
      'courseId': activeCourseId,
      'sectionId': selection['sectionId'],
      'lectureId': selection['lectureId'],
    });
  }

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<HomeController>()) Get.find<HomeController>().syncSelectedNav('/live');
    return CoursePageShell(
      title: 'Live Classes',
      content: checking
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 76),
              child: Center(
                child: CircularProgressIndicator(color: blue),
              ),
            )
          : active
              ? _activeContent()
              : _emptyContent(),
    );
  }

  Widget _activeContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          eyebrow: 'LEARN TOGETHER',
          title: 'Your classroom is ready',
          subtitle: 'Join the live session and learn directly from your teacher.',
        ),
        const SizedBox(height: 22),
        _GlassPanel(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 620;
              final icon = Container(
                width: compact ? 76 : 104,
                height: compact ? 76 : 104,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, blue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: blue.withOpacity(.22),
                      blurRadius: 22,
                      offset: const Offset(0, 9),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.video_camera_front_rounded,
                  color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white,
                  size: 48,
                ),
              );
              final details = Column(
                crossAxisAlignment: compact
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xffffe9ed),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 8, color: Color(0xffe53955)),
                        SizedBox(width: 6),
                        Text(
                          'LIVE NOW',
                          style: TextStyle(
                            color: Color(0xffc62845),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: .8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    activeTitle,
                    textAlign: compact ? TextAlign.center : TextAlign.start,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Your teacher is ready. Enter the classroom to watch the lesson and participate in the session.',
                    textAlign: TextAlign.start,
                    style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffa8bcd8) : slate, height: 1.5, fontSize: 13),
                  ),
                ],
              );
              final joinButton = SizedBox(
                width: compact ? double.infinity : null,
                child: ElevatedButton.icon(
                  onPressed: _openLiveClass,
                  icon: Icon(activeRole == 'teacher'
                      ? Icons.video_call_rounded
                      : Icons.play_arrow_rounded),
                  label: Text(activeRole == 'teacher'
                      ? 'Host live class'
                      : 'Join live class'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: icon),
                    const SizedBox(height: 18),
                    details,
                    const SizedBox(height: 20),
                    joinButton,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 22),
                  Expanded(child: details),
                  const SizedBox(width: 18),
                  joinButton,
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        const Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _InfoTile(icon: Icons.school_rounded, label: 'Expert-led learning'),
            _InfoTile(icon: Icons.chat_bubble_outline_rounded, label: 'Interactive class'),
            _InfoTile(icon: Icons.devices_rounded, label: 'Learn on any device'),
          ],
        ),
      ],
    );
  }

  Widget _emptyContent() {
    final noClass = status == 'No live classes available';
    final needsLogin = status == 'Sign in to join live classes';
    return Column(
      children: [
        const _SectionHeading(
          eyebrow: 'LIVE LEARNING',
          title: 'Stay connected to your classroom',
          subtitle: 'Your upcoming and active sessions will appear here.',
        ),
        const SizedBox(height: 22),
        _GlassPanel(
          child: Column(
            children: [
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: blue.withOpacity(.09),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  noClass ? Icons.event_available_rounded : needsLogin ? Icons.lock_outline_rounded : Icons.videocam_off_rounded,
                  size: 42,
                  color: blue,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: navy,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                noClass
                    ? 'There are no active live sessions published by the academy right now. Please check again later.'
                    : needsLogin
                        ? 'Sign in with your student account to request access to the active classroom.'
                        : 'Refresh to check the latest classroom status. $status',
                textAlign: TextAlign.center,
                style: const TextStyle(color: slate, height: 1.5),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: needsLogin ? () => Get.toNamed(AppRoutes.login) : _refresh,
                icon: Icon(needsLogin ? Icons.login_rounded : Icons.refresh_rounded),
                label: Text(needsLogin ? 'Sign in' : 'Refresh status'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        const SizedBox(height: 6),
        Text(
          eyebrow,
          style: const TextStyle(
            color: Color(0xff086fe8),
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: dark ? const Color(0xfff4f7ff) : Color(0xff092b70),
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: dark ? const Color(0xffa8bcd8) : const Color(0xff496481),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;

  const _GlassPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: (dark ? const Color(0xff102b4b) : Colors.white).withOpacity(.82),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: dark ? const Color(0x665e91c8) : Colors.white.withOpacity(.95), width: 1.3),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff086fe8).withOpacity(.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: (dark ? const Color(0xff173454) : Colors.white).withOpacity(.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? const Color(0x665e91c8) : const Color(0xffc5e3ff)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xff086fe8), size: 17),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: dark ? const Color(0xfff4f7ff) : const Color(0xff092b70),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
