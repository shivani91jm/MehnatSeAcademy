import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/checkoutpage.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/pages/course/VideoPlayerPage.dart';
import 'package:mehnatse_product/pages/tests/CoursePracticeTestsPage.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';

class CourseDetailsPage extends StatefulWidget {
  final int courseId;
  final int userId;

  const CourseDetailsPage({
    super.key,
    required this.courseId,
    required this.userId,
  });

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  late CourseController viewModel;
  int _selectedTab = 0;
  late final String _controllerTag;

  @override
  void initState() {
    super.initState();

    _controllerTag = 'course-details-${widget.courseId}-${widget.userId}-${identityHashCode(this)}';
    viewModel = Get.put(
      CourseController(repository: CourseRepository()),
      tag: _controllerTag,
    );

    viewModel.getCourseDetails(
      courseId: widget.courseId,
      userId: widget.userId,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<CourseController>(tag: _controllerTag)) {
      Get.delete<CourseController>(tag: _controllerTag, force: true);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Course Details',
      content: Obx(() {
        if (viewModel.isLoadingDetials.value) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final course = viewModel.courseDetails.value;
        if (course == null) {
          final message = viewModel.errordetailMessage.value;
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.menu_book_outlined, size: 42, color: Color(0xff64748b)),
                  const SizedBox(height: 12),
                  Text(
                    message.isEmpty ? 'Course details are not available.' : message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => viewModel.getCourseDetails(
                      courseId: widget.courseId,
                      userId: widget.userId,
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }
        return _buildCourse(course);
      }),
    );
  }

  Widget _buildCourse(CourseDetailsResponse data) {
    final course = data.course;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 60,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Breadcrumb
              const Text(
                'My Courses  >  Details',
                style: TextStyle(color: Colors.blueGrey, fontSize: 13),
              ),

              const SizedBox(height: 20),

              // HEADER
              if (isMobile)
                _mobileHeader(course)
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _courseInfo(course)),
                    const SizedBox(width: 30),
                    _courseCard(course),
                  ],
                ),

              if (isMobile) ...[
                const SizedBox(height: 20),
                _courseCard(course),
              ],

              const SizedBox(height: 25),

              _buildTabs(),

              const SizedBox(height: 20),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _selectedTab == 0
                    ? _buildDescriptionTab(course)
                    : _selectedTab == 1
                        ? _buildVideoTab(data)
                        : _buildTestTab(course),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabs() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const labels = ['Description', 'Video', 'Test'];
    const icons = [Icons.info_outline_rounded, Icons.play_circle_outline_rounded, Icons.quiz_outlined];
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff0b203a) : const Color(0xffedf4fc),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? const Color(0xff365779) : const Color(0xffd9e7f6)),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final selected = _selectedTab == index;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
                decoration: BoxDecoration(
                  color: selected ? (dark ? const Color(0xff315b88) : Colors.white) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: selected && !dark
                      ? [BoxShadow(color: Colors.black.withOpacity(.07), blurRadius: 8, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[index], size: 17, color: selected
                        ? (dark ? const Color(0xffffd76a) : const Color(0xff3155d9))
                        : (dark ? const Color(0xffcad8ee) : const Color(0xff64748b))),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(labels[index], maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? (dark ? Colors.white : const Color(0xff172554))
                              : (dark ? const Color(0xffcad8ee) : const Color(0xff64748b)),
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 13,
                        )),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDescriptionTab(CourseDetails course) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return _contentPanel(
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('About this course', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
          color: dark ? Colors.white : const Color(0xff172554))),
        const SizedBox(height: 10),
        Text(
          (course.description ?? '').trim().isEmpty ? 'Course description will be available soon.' : course.description!,
          style: TextStyle(height: 1.65, fontSize: 14,
            color: dark ? const Color(0xffd2def0) : const Color(0xff475569)),
        ),
        const SizedBox(height: 18),
        _infoLine(Icons.menu_book_rounded, 'Structured lessons', dark),
        const SizedBox(height: 10),
        _infoLine(Icons.ondemand_video_rounded, 'On-demand video lectures', dark),
        const SizedBox(height: 10),
        _infoLine(Icons.quiz_outlined, 'Practice tests and progress review', dark),
      ]),
    );
  }

  Widget _buildVideoTab(CourseDetailsResponse data) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (!data.course.enrolled || data.course.expired) {
      return _contentPanel(Row(
        children: [
          Icon(Icons.lock_outline_rounded,
              color: dark ? const Color(0xffffd76a) : const Color(0xff3155d9), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              data.course.expired
                  ? 'Your course access has expired. Renew access to watch the lectures.'
                  : 'Purchase this course to unlock its video lectures.',
              style: TextStyle(
                color: dark ? const Color(0xffd2def0) : const Color(0xff475569),
                height: 1.5,
              ),
            ),
          ),
        ],
      ));
    }
    final total = data.course.sections.fold<int>(0, (sum, section) => sum + section.lectures.length);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Course videos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900,
        color: dark ? Colors.white : const Color(0xff172554))),
      const SizedBox(height: 5),
      Text('$total lectures • Select a lesson to start watching',
        style: TextStyle(fontSize: 13, color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b))),
      const SizedBox(height: 14),
      _buildSections(data),
    ]);
  }

  Widget _buildTestTab(CourseDetails course) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (!course.enrolled || course.expired) {
      return _contentPanel(Row(children: [
        Icon(Icons.lock_outline_rounded, color: dark ? const Color(0xffffd76a) : const Color(0xff3155d9), size: 28),
        const SizedBox(width: 12),
        Expanded(child: Text(
          course.expired ? 'Your course access has expired. Renew access to attempt tests.' : 'Purchase this course to unlock its practice tests.',
          style: TextStyle(color: dark ? const Color(0xffd2def0) : const Color(0xff475569), height: 1.5),
        )),
      ]));
    }
    return _courseTestsCard(course);
  }

  Widget _contentPanel(Widget child) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff102b4b) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? const Color(0xff42658b) : const Color(0xffdbe7f5)),
      ),
      child: child,
    );
  }

  Widget _infoLine(IconData icon, String label, bool dark) => Row(children: [
    Icon(icon, size: 19, color: dark ? const Color(0xff9fb8ff) : const Color(0xff3155d9)),
    const SizedBox(width: 10),
    Expanded(child: Text(label, style: TextStyle(color: dark ? const Color(0xffd2def0) : const Color(0xff475569), fontWeight: FontWeight.w600))),
  ]);

  Widget _courseInfo(CourseDetails course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
             Icon(
              Icons.calendar_today_outlined,
              size: 17,
              color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffcad8ee) : Colors.grey,
            ),
            const SizedBox(width: 7),
            Text(
              'Validity: ${course.expired ? 'Expired' : '365 Days'}',
              style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffcad8ee) : Colors.grey),
            ),
          ],
        ),

        const SizedBox(height: 18),

        if (course.description != null)
          Text(
            course.description.toString(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffd2def0) : const Color(0xff334155), height: 1.5),
          ),
      ],
    );
  }

  Widget _mobileHeader(CourseDetails course) {
    return _courseInfo(course);
  }

  Widget _courseCard(CourseDetails course) {
    return Container(
      width: MediaQuery.sizeOf(context).width < 700
          ? (MediaQuery.sizeOf(context).width - 32)
                .clamp(240.0, 420.0)
                .toDouble()
          : 315.0,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Course Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child:
                course.thumbnail != null &&
                    course.thumbnail.toString().isNotEmpty
                ? Image.network(
                    course.thumbnail!,
                    width: double.infinity,
                    height: 165,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return _imagePlaceholder();
                    },
                  )
                : _imagePlaceholder(),
          ),

          const SizedBox(height: 12),

          Text(
            course.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffcad8ee) : Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                'Validity: ${course.expired ? 'Expired' : '365 Days'}',
                style: TextStyle(fontSize: 13, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffcad8ee) : Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: course.enrolled
                  ? null
                  : () {
                      final product = Course(
                        id: course.id,
                        category: 'Course',
                        title: course.title,
                        shortDescription: course.description ?? '',
                        fullDescription: course.description ?? '',
                        teacherName: 'Mehnat Se Academy',
                        price: course.price,
                        durationDays: 365,
                        image: course.thumbnail ?? '',
                        status: 'active',
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CheckoutPage(product: product),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: Text(course.enrolled ? 'Purchased' : 'Buy Course'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 165,
      width: double.infinity,
      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff29496c) : Colors.grey.shade200,
      child: Icon(Icons.school, size: 55, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffcad8ee) : Colors.grey),
    );
  }

  Widget _buildSections(CourseDetailsResponse data) {
    final sections = data.course.sections;
    final allLectures = sections.expand((section) => section.lectures).toList(growable: false);

    if (sections.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Text('No course content available'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sections.length,
      itemBuilder: (context, index) {
        final section = sections[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff102b4b) : Colors.white,
            border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff42658b) : const Color(0xffdbe7f5)),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(.07), blurRadius: 8),
            ],
          ),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: (Theme.of(context).brightness == Brightness.dark ? const Color(0xff29496c) : Colors.blue.shade50),
              child: Icon(Icons.folder_outlined, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffa9c5ff) : Colors.blue),
            ),

            title: Text(
              section.title,
              style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : const Color(0xff172554)),
            ),

            subtitle: Text(
              '${section.lectures.length} Lectures',
              style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b)),
            ),

            children: section.lectures
                .map((lecture) => _lectureTile(lecture, allLectures))
                .toList(),
          ),
        );
      },
    );
  }

  // Widget _lectureTile(Lecture lecture) {
  //   final bool hasVideo =
  //       lecture.videoUrl != null &&
  //           lecture.videoUrl.toString().isNotEmpty;
  //
  //   return ListTile(
  //     leading: CircleAvatar(
  //       child: Icon(
  //         lecture.completed!
  //             ? Icons.check
  //             : hasVideo
  //             ? Icons.play_arrow
  //             : Icons.lock,
  //       ),
  //     ),
  //
  //     title: Text(
  //       lecture.title!,
  //     ),
  //
  //     subtitle: Text(
  //       _formatDuration(lecture.duration!),
  //     ),
  //
  //     trailing: lecture.completed!
  //         ? const Icon(
  //       Icons.check_circle,
  //       color: Colors.green,
  //     )
  //         : hasVideo
  //         ? const Icon(
  //       Icons.play_circle_outline,
  //     )
  //         : const Icon(
  //       Icons.lock_outline,
  //       color: Colors.grey,
  //     ),
  //
  //     onTap: !hasVideo
  //         ? null
  //         : () {
  //
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (_) => StudentCourseVideoPage(
  //             title: lecture.title!,
  //             videoUrl: lecture.hlsLiveUrl.toString(),
  //             lectureId: 1,
  //           )
  //         ),
  //       );
  //
  //     },
  //   );
  // }

  Widget _lectureTile(Lecture lecture, List<Lecture> playlist) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final videoUrl = _lectureUrl(lecture);
    final hasVideo = videoUrl.isNotEmpty;
    final isRecording = (lecture.recordingStatus ?? '').toLowerCase() == 'recording';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: dark ? const Color(0xff29496c) : const Color(0xffe8f1ff),
        child: Icon(
          lecture.completed == true
              ? Icons.check
              : hasVideo
                  ? Icons.play_arrow
                  : Icons.lock,
        ),
      ),
      title: Text(lecture.title ?? '', style: TextStyle(color: dark ? Colors.white : const Color(0xff172554), fontWeight: FontWeight.w700)),
      subtitle: Text(
        isRecording
            ? 'LIVE CLASS • ${_formatDuration(lecture.duration ?? 0)}'
            : _formatDuration(lecture.duration ?? 0),
        style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b)),
      ),
      trailing: isRecording
          ? const Icon(Icons.circle, color: Colors.red, size: 13)
          : hasVideo
              ? const Icon(Icons.play_circle_outline)
              : const Icon(Icons.lock_outline),
      onTap: !hasVideo ? null : () => _openLecture(lecture, playlist),
    );
  }

  String _lectureUrl(Lecture lecture) {
    final liveUrl = lecture.hlsLiveUrl?.trim() ?? '';
    final archiveUrl = lecture.hlsArchiveUrl?.trim() ?? '';
    final videoUrl = lecture.videoUrl?.trim() ?? '';
    final isRecording = (lecture.recordingStatus ?? '').toLowerCase() == 'recording';
    if (isRecording && liveUrl.startsWith('http')) return liveUrl;
    if (archiveUrl.startsWith('http')) return archiveUrl;
    if (videoUrl.startsWith('http')) return videoUrl;
    if (liveUrl.startsWith('http')) return liveUrl;
    return '';
  }

  void _openLecture(
    Lecture lecture,
    List<Lecture> playlist, {
    bool replaceCurrent = false,
  }) {
    final currentIndex = playlist.indexWhere((item) => item.id == lecture.id);
    Lecture? nextLecture;
    for (var index = currentIndex + 1; index < playlist.length; index++) {
      if (_lectureUrl(playlist[index]).isNotEmpty) {
        nextLecture = playlist[index];
        break;
      }
    }

    final next = nextLecture;
    final liveUrl = lecture.hlsLiveUrl?.trim() ?? '';
    final archiveUrl = lecture.hlsArchiveUrl?.trim() ?? '';
    final isRecording = (lecture.recordingStatus ?? '').toLowerCase() == 'recording';
    final route = MaterialPageRoute<void>(
      builder: (_) => StudentCourseVideoPage(
        lectureId: lecture.id ?? 0,
        title: lecture.title ?? 'Lecture',
        videoUrl: _lectureUrl(lecture),
        liveUrl: liveUrl,
        archiveUrl: archiveUrl,
        roomName: lecture.roomName?.trim() ?? '',
        isLive: isRecording,
        hasNextVideo: next != null,
        onNextVideo: next == null
            ? null
            : () => _openLecture(next, playlist, replaceCurrent: true),
      ),
    );

    if (replaceCurrent) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  Widget _courseTestsCard(CourseDetails course) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final title = Text(
      'Course practice tests',
      style: TextStyle(color: dark ? Colors.white : const Color(0xff092b70), fontSize: 16, fontWeight: FontWeight.w900),
    );
    final description = Text(
      'Attempt topic questions, review your answers and earn achievement badges.',
      style: TextStyle(color: dark ? const Color(0xffcad8ee) : const Color(0xff496481), fontSize: 12, height: 1.4),
    );
    final button = ElevatedButton.icon(
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => CoursePracticeTestsPage(courseId: course.id, courseTitle: course.title),
      )),
      icon: const Icon(Icons.play_arrow_rounded),
      label: const Text('Start test'),
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff3155d9), foregroundColor: Colors.white),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff102b4b) : const Color(0xfff0f6ff),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dark ? const Color(0xff42658b) : const Color(0xffc5e3ff)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;
          final information = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.fact_check_rounded, color: Color(0xff4f63d8), size: 30),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 4), description])),
            ],
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [information, const SizedBox(height: 14), Align(alignment: Alignment.centerLeft, child: button)],
            );
          }
          return Row(
            children: [Expanded(child: information), const SizedBox(width: 14), button],
          );
        },
      ),
    );
  }

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${secs.toString().padLeft(2, '0')}';
    }

    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}

