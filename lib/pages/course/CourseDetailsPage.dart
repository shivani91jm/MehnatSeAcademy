import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';

import 'package:mehnatse_product/models/course/CourseDetails.dart';
import 'package:mehnatse_product/models/course/Course.dart';

import 'package:mehnatse_product/checkoutpage.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';

import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/pages/widget/CourseHtmlDescription.dart';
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
  State<CourseDetailsPage> createState() =>
      _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  late CourseController viewModel;

  late final String _controllerTag;

  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();

    _controllerTag =
    'course-details-${widget.courseId}-${widget.userId}-${identityHashCode(this)}';

    viewModel = Get.put(
      CourseController(
        repository: CourseRepository(),
      ),
      tag: _controllerTag,
    );

    _loadCourseDetails();
  }

  Future<void> _loadCourseDetails() async {
    // Load verified enrollments before deciding whether this course can be bought.
    if (Get.isRegistered<MyCoursesController>()) {
      await Get.find<MyCoursesController>().refreshCourses();
    }
    // course_details.php does not return catalogue-only fields such as
    // short_description, category, teacher_name or duration_days.
    // Load the catalogue too so the details screen can show the real values
    // instead of silently displaying empty fields or invented defaults.
    await viewModel.getCourses();
    await viewModel.getCourseDetails(
      courseId: widget.courseId,
      userId: widget.userId,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<CourseController>(
      tag: _controllerTag,
    )) {
      Get.delete<CourseController>(
        tag: _controllerTag,
        force: true,
      );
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
            padding: EdgeInsets.all(40),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final data = viewModel.courseDetails.value;

        if (data == null) {
          return _errorView(
            viewModel.errordetailMessage.value,
          );
        }

        return _buildCourse(data, _catalogCourse(data.course.id));
      }),
    );
  }

  // ============================================================
  // ERROR VIEW
  // ============================================================

  Widget _errorView(String message) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 55,
              color: dark
                  ? const Color(0xffcad8ee)
                  : const Color(0xff64748b),
            ),

            const SizedBox(height: 15),

            Text(
              message.isEmpty
                  ? 'Course details are not available.'
                  : message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: dark ? Colors.white : const Color(0xff172554),
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: _loadCourseDetails,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MAIN COURSE
  // ============================================================

  Course? _catalogCourse(int courseId) {
    for (final item in viewModel.courses) {
      if (item.id == courseId) return item;
    }
    return null;
  }

  String? _firstNonEmpty(Iterable<String?> values) {
    for (final value in values) {
      final normalized = value?.trim();
      if (normalized != null && normalized.isNotEmpty) return normalized;
    }
    return null;
  }

  Widget _buildCourse(CourseDetailsResponse data, Course? catalog) {
    final course = data.course;
    final fullDescription = _firstNonEmpty([
      course.description,
      catalog?.fullDescription,
    ]);
    final shortDescription = _firstNonEmpty([
      course.shortDescription,
      catalog?.shortDescription,
    ]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 45,
            vertical: 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Courses  >  Details',
                style: TextStyle(
                  color: Color(0xff64748b),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              if (isMobile)
                _courseInfo(course, catalog, shortDescription)
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _courseInfo(course, catalog, shortDescription),
                    ),
                    const SizedBox(width: 30),
                    _courseCard(course, catalog),
                  ],
                ),
              if (isMobile) ...[
                const SizedBox(height: 20),
                _courseCard(course, catalog),
              ],
              const SizedBox(height: 28),
              _buildDescriptionTab(course, catalog, fullDescription),
              const SizedBox(height: 28),
              _buildTabs(),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _selectedTab == 0
                    ? _buildVideoTab(data)
                    : _buildTestTab(course),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // COURSE INFORMATION
  // ============================================================

  Widget _courseInfo(
    CourseDetails course,
    Course? catalog,
    String? shortDescription,
  ) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final metadataColor =
        dark ? const Color(0xffcad8ee) : const Color(0xff475569);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.title,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: dark ? Colors.white : const Color(0xff172554),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 9,
          runSpacing: 8,
          children: [
            if ((catalog?.category ?? '').trim().isNotEmpty)
              _detailChip(Icons.category_outlined, catalog!.category, dark),
            if ((catalog?.teacherName ?? '').trim().isNotEmpty)
              _detailChip(Icons.person_outline_rounded, catalog!.teacherName, dark),
            _detailChip(
              Icons.calendar_today_outlined,
              'Validity: ${catalog?.durationDays ?? course.durationDays} days',
              dark,
            ),
            if ((catalog?.lastUpdated ?? '').trim().isNotEmpty)
              _detailChip(Icons.update_rounded, 'Updated: ${catalog!.lastUpdated}', dark),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          _validityText(course),
          style: TextStyle(
            color: metadataColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (shortDescription != null) ...[
          const SizedBox(height: 14),
          CourseHtmlDescription(
            html: shortDescription,
            fontSize: 14,
            lineHeight: 1.6,
            textColor: dark
                ? const Color(0xffd2def0)
                : const Color(0xff334155),
          ),
        ],
        const SizedBox(height: 15),
        _accessBadge(course),
      ],
    );
  }

  Widget _detailChip(IconData icon, String label, bool dark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff173454) : const Color(0xffeef3ff),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: dark ? const Color(0xff42658b) : const Color(0xffdbe4ff),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: dark ? const Color(0xffffd76a) : const Color(0xff3155d9),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: dark ? const Color(0xffe2eaf7) : const Color(0xff334155),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  bool _isCoursePurchased(CourseDetails course) {
    final enrolledFromAccount = Get.isRegistered<MyCoursesController>() &&
        Get.find<MyCoursesController>().purchasedCourseIds.contains(course.id);
    return course.enrolled || enrolledFromAccount;
  }

  bool _isCourseExpired(CourseDetails course) {
    if (course.expired) return true;
    if (!Get.isRegistered<MyCoursesController>()) return false;
    final matches = Get.find<MyCoursesController>().enrolledCourses
        .where((item) => item.id == course.id);
    return matches.isNotEmpty && matches.first.expired == true;
  }

  String _validityText(CourseDetails course) {
    if (!_isCoursePurchased(course)) {
      return 'Course validity: 365 Days';
    }

    if (_isCourseExpired(course)) {
      return 'Course access expired';
    }

    if (course.remainingDays > 0) {
      return '${course.remainingDays} days remaining';
    }

    if (course.expiresAt != null &&
        course.expiresAt!.isNotEmpty) {
      return 'Expires: ${course.expiresAt}';
    }

    return 'Course access active';
  }

  Widget _accessBadge(CourseDetails course) {
    final active = _isCoursePurchased(course) && !_isCourseExpired(course);

    final color = active
        ? const Color(0xff16a36a)
        : const Color(0xffd97706);

    final label = active
        ? 'Course Purchased'
        : _isCourseExpired(course)
        ? 'Access Expired'
        : 'Not Purchased';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(.35),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }

  // ============================================================
  // COURSE CARD
  // ============================================================

  Widget _courseCard(CourseDetails course, Course? catalog) {
    final purchased = _isCoursePurchased(course);
    final expired = _isCourseExpired(course);
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    final mobile =
        MediaQuery.sizeOf(context).width < 700;

    return Container(
      width: mobile
          ? (MediaQuery.sizeOf(context).width - 32)
          .clamp(240.0, 420.0)
          .toDouble()
          : 315,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xff173454)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark
              ? const Color(0xff42658b)
              : const Color(0xffdbe7f5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.10),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: _courseImage(course),
          ),

          const SizedBox(height: 13),

          Text(
            course.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: dark
                  ? Colors.white
                  : const Color(0xff172554),
            ),
          ),

          if ((catalog?.teacherName ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              'By ${catalog!.teacherName}',
              style: TextStyle(
                color: dark ? const Color(0xffcad8ee) : const Color(0xff64748b),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 9),

          if (!purchased || expired)
            Text(
              '₹${course.price.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: dark
                    ? const Color(0xffffd76a)
                    : const Color(0xff3155d9),
              ),
            )
          else
            const Text(
              'Already Purchased',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: Color(0xff16a36a),
              ),
            ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: purchased && !expired
                  ? () => setState(() => _selectedTab = 1)
                  : () => _openCheckout(course, catalog),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff3155d9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                purchased && !expired
                    ? 'Continue Learning'
                    : expired
                    ? 'Renew Course'
                    : 'Buy Course',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _courseImage(CourseDetails course) {
    final image = course.thumbnail?.trim() ?? '';

    if (image.isEmpty) {
      return _imagePlaceholder();
    }

    return Image.network(
      image,
      height: 175,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder() {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 175,
      width: double.infinity,
      color: dark
          ? const Color(0xff29496c)
          : const Color(0xffe8eef7),
      child: Icon(
        Icons.school_rounded,
        size: 60,
        color: dark
            ? const Color(0xffcad8ee)
            : const Color(0xff64748b),
      ),
    );
  }

  void _openCheckout(CourseDetails course, Course? catalog) {
    final product = Course(
      id: course.id,
      category: catalog?.category ?? 'Course',
      title: course.title,
      shortDescription: catalog?.shortDescription ?? '',
      fullDescription: course.description?.trim().isNotEmpty == true
          ? course.description!
          : catalog?.fullDescription ?? '',
      teacherName: catalog?.teacherName ?? 'Mehnat Se Academy',
      price: course.price,
      durationDays: catalog?.durationDays ?? course.durationDays,
      image: course.thumbnail ?? catalog?.image ?? '',
      status: catalog?.status ?? 'active',
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutPage(
          product: product,
        ),
      ),
    );
  }

  // ============================================================
  // TABS
  // ============================================================

  Widget _buildTabs() {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    const labels = [
      'Videos & Live',
      'Tests',
    ];

    const icons = [
      Icons.play_circle_outline_rounded,
      Icons.quiz_outlined,
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xff0b203a)
            : const Color(0xffedf4fc),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dark
              ? const Color(0xff365779)
              : const Color(0xffd9e7f6),
        ),
      ),
      child: Row(
        children: List.generate(
          labels.length,
              (index) {
            final selected = _selectedTab == index;

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  setState(() {
                    _selectedTab = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    vertical: 13,
                    horizontal: 5,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? dark
                        ? const Color(0xff315b88)
                        : Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icons[index],
                        size: 17,
                        color: selected
                            ? dark
                            ? const Color(0xffffd76a)
                            : const Color(0xff3155d9)
                            : dark
                            ? const Color(0xffcad8ee)
                            : const Color(0xff64748b),
                      ),

                      const SizedBox(width: 6),

                      Flexible(
                        child: Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected
                                ? FontWeight.w900
                                : FontWeight.w600,
                            color: selected
                                ? dark
                                ? Colors.white
                                : const Color(0xff172554)
                                : dark
                                ? const Color(0xffcad8ee)
                                : const Color(0xff64748b),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // DESCRIPTION TAB
  // ============================================================

  Widget _buildDescriptionTab(
    CourseDetails course,
    Course? catalog,
    String? fullDescription,
  ) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return _contentPanel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About this course',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: dark
                  ? Colors.white
                  : const Color(0xff172554),
            ),
          ),

          const SizedBox(height: 12),

          if ((catalog?.category ?? '').trim().isNotEmpty)
            Text(
              catalog!.category,
              style: TextStyle(
                color: dark ? const Color(0xffffd76a) : const Color(0xff3155d9),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          if (fullDescription == null)
            Text(
              'The course description has not been added by the administrator yet.',
              style: TextStyle(
                height: 1.7,
                fontSize: 14,
                color: dark
                    ? const Color(0xffd2def0)
                    : const Color(0xff475569),
              ),
            )
          else
            CourseHtmlDescription(
              html: fullDescription,
              fontSize: 15,
              lineHeight: 1.8,
              textColor: dark
                  ? const Color(0xffe2eaf7)
                  : const Color(0xff334155),
            ),

          const SizedBox(height: 20),

          _infoLine(
            Icons.menu_book_rounded,
            'Structured lessons',
          ),

          const SizedBox(height: 12),

          _infoLine(
            Icons.ondemand_video_rounded,
            'Video lectures and live classes',
          ),

          const SizedBox(height: 12),

          _infoLine(
            Icons.quiz_outlined,
            'Practice tests and progress review',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // VIDEO TAB
  // ============================================================

  Widget _buildVideoTab(CourseDetailsResponse data) {
    final course = data.course;

    if (!_isCoursePurchased(course) || _isCourseExpired(course)) {
      return _lockedPanel(
        _isCourseExpired(course)
            ? 'Your course access has expired. Renew your course to watch lectures.'
            : 'Purchase this course to unlock its video lectures.',
      );
    }

    final total = course.sections.fold<int>(
      0,
          (sum, section) => sum + section.lectures.length,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Course videos',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xff172554),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '$total lectures • Select a lesson to start watching',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xff64748b),
          ),
        ),

        const SizedBox(height: 15),

        _buildSections(course.sections),
      ],
    );
  }

  // ============================================================
  // SECTIONS
  // ============================================================

  Widget _buildSections(List<CourseSection> sections) {
    if (sections.isEmpty) {
      return _contentPanel(
        const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'No course content available.',
            ),
          ),
        ),
      );
    }

    final allLectures = sections
        .expand((section) => section.lectures)
        .toList(growable: false);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sections.length,
      itemBuilder: (context, index) {
        final section = sections[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xff102b4b)
                : Colors.white,
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xff42658b)
                  : const Color(0xffdbe7f5),
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: ExpansionTile(
            leading: const CircleAvatar(
              child: Icon(Icons.folder_outlined),
            ),
            title: Text(
              section.title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xff172554),
              ),
            ),
            subtitle: Text(
              '${section.lectures.length} Lectures',
            ),
            children: section.lectures.map((lecture) {
              return _lectureTile(
                lecture,
                allLectures,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // ============================================================
  // LECTURE TILE
  // ============================================================



  // ============================================================
  // LECTURE URL SELECTION
  // ============================================================

  String _lectureUrl(Lecture lecture) {
    final status =
    (lecture.recordingStatus ?? '').toLowerCase();

    final liveUrl =
        lecture.hlsLiveUrl?.trim() ?? '';

    final archiveUrl =
        lecture.hlsArchiveUrl?.trim() ?? '';

    final recordingUrl =
        lecture.recordingUrl?.trim() ?? '';

    final videoUrl =
        lecture.videoUrl?.trim() ?? '';

    // Currently live: prefer live HLS.
    if (status == 'recording') {
      if (_isHttpUrl(liveUrl)) return liveUrl;

      if (_isHttpUrl(videoUrl)) return videoUrl;

      return '';
    }

    // Recording still processing: do not show an
    // unfinished archive as a completed recording.
    if (status == 'processing') {
      return '';
    }

    // Recording ready: prefer final recording URL.
    if (status == 'ready') {
      if (_isHttpUrl(recordingUrl)) return recordingUrl;

      if (_isHttpUrl(archiveUrl)) return archiveUrl;

      if (_isHttpUrl(videoUrl)) return videoUrl;

      return '';
    }

    // Normal video lecture.
    if (_isHttpUrl(videoUrl)) return videoUrl;

    if (_isHttpUrl(recordingUrl)) return recordingUrl;

    if (_isHttpUrl(archiveUrl)) return archiveUrl;

    if (_isHttpUrl(liveUrl)) return liveUrl;

    return '';
  }

  Widget _lectureTile(Lecture lecture, List<Lecture> playlist) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    final videoUrl = _lectureUrl(lecture);
    final hasVideo = videoUrl.isNotEmpty;

    final thumbnail = ApiConfig.resolveResourceUrl(
      lecture.thumbnailUrl ?? '',
    );

    final isRecording =
        (lecture.recordingStatus ?? '').toLowerCase() == 'recording';

    return InkWell(
      onTap: !hasVideo
          ? null
          : () => _openLecture(lecture, playlist),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // VIDEO THUMBNAIL
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 140,
                height: 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (thumbnail.isNotEmpty)
                      Image.network(
                        thumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return _lecturePlaceholder();
                        },
                      )
                    else
                      _lecturePlaceholder(),

                    Container(
                      color: Colors.black.withOpacity(.20),
                      child: Icon(
                        isRecording
                            ? Icons.sensors
                            : Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 16),

            // LECTURE INFORMATION
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lecture.title ?? 'Lecture',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      color: dark
                          ? Colors.white
                          : const Color(0xff172554),
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  if ((lecture.description ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    CourseHtmlDescription(
                      html: lecture.description!,
                      maxHeight: 42,
                      fontSize: 12,
                      lineHeight: 1.35,
                      textColor: dark
                          ? const Color(0xffcad8ee)
                          : const Color(0xff64748b),
                    ),
                  ],

                  const SizedBox(height: 10),

                  Text(
                    isRecording
                        ? 'LIVE CLASS'
                        : _formatDuration(lecture.duration ?? 0),
                    style: TextStyle(
                      color: isRecording
                          ? Colors.red
                          : dark
                          ? const Color(0xffcad8ee)
                          : const Color(0xff64748b),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (lecture.completed == true)
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 18,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Completed',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  else
                    Icon(
                      hasVideo
                          ? Icons.play_circle_outline
                          : Icons.lock_outline,
                      color: dark ? Colors.white70 : Colors.blueGrey,
                      size: 24,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lecturePlaceholder() {
    return Container(
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xff29496c)
          : const Color(0xffe8eef7),
      child: const Icon(
        Icons.video_library_outlined,
        size: 30,
        color: Colors.blueGrey,
      ),
    );
  }

  bool _isHttpUrl(String value) {
    return value.startsWith('https://') ||
        value.startsWith('http://');
  }

  // ============================================================
  // OPEN LECTURE
  // ============================================================

  void _openLecture(
      Lecture lecture,
      List<Lecture> playlist, {
        bool replaceCurrent = false,
      }) {
    final currentIndex = playlist.indexWhere(
          (item) => item.id == lecture.id,
    );

    Lecture? nextLecture;

    for (
    var index = currentIndex + 1;
    index < playlist.length;
    index++
    ) {
      if (_lectureUrl(playlist[index]).isNotEmpty) {
        nextLecture = playlist[index];
        break;
      }
    }

    final liveUrl =
        lecture.hlsLiveUrl?.trim() ?? '';

    final archiveUrl =
        lecture.hlsArchiveUrl?.trim() ?? '';

    final isLive =
        (lecture.recordingStatus ?? '').toLowerCase() ==
            'recording';

    final next = nextLecture;

    final route = MaterialPageRoute<void>(
      builder: (_) => StudentCourseVideoPage(
        lectureId: lecture.id ?? 0,
        title: lecture.title ?? 'Lecture',
        videoUrl: _lectureUrl(lecture),
        liveUrl: liveUrl,
        archiveUrl: archiveUrl,
        isLive: isLive,
        pdfUrl: lecture.pdfUrl ?? '',
        description: lecture.description ?? '',
        playlist: playlist,
        currentLectureId: lecture.id ?? 0,
        onSelectLecture: (selectedLecture) {
          _openLecture(
            selectedLecture,
            playlist,
            replaceCurrent: true,
          );
        },
        hasNextVideo: next != null,
        onNextVideo: next == null
            ? null
            : () {
          _openLecture(
            next,
            playlist,
            replaceCurrent: true,
          );
        },
      ),
    );

    if (replaceCurrent) {
      Navigator.of(context).pushReplacement(route);
    } else {
      Navigator.of(context).push(route);
    }
  }

  // ============================================================
  // TEST TAB
  // ============================================================

  Widget _buildTestTab(CourseDetails course) {
    if (!_isCoursePurchased(course) || _isCourseExpired(course)) {
      return _lockedPanel(
        _isCourseExpired(course)
            ? 'Renew your course access to attempt tests.'
            : 'Purchase this course to unlock practice tests.',
      );
    }

    return _courseTestsCard(course);
  }

  Widget _courseTestsCard(CourseDetails course) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xff102b4b)
            : const Color(0xfff0f6ff),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dark
              ? const Color(0xff42658b)
              : const Color(0xffc5e3ff),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;

          final information = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.fact_check_rounded,
                color: Color(0xff4f63d8),
                size: 30,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Course practice tests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: dark
                            ? Colors.white
                            : const Color(0xff092b70),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Attempt topic questions, review answers and track your preparation.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: dark
                            ? const Color(0xffcad8ee)
                            : const Color(0xff496481),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final button = ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CoursePracticeTestsPage(
                    courseId: course.id,
                    courseTitle: course.title,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start test'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff3155d9),
              foregroundColor: Colors.white,
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                information,
                const SizedBox(height: 15),
                Align(
                  alignment: Alignment.centerLeft,
                  child: button,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: information),
              const SizedBox(width: 15),
              button,
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // COMMON PANELS
  // ============================================================

  Widget _contentPanel(Widget child) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xff102b4b)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark
              ? const Color(0xff42658b)
              : const Color(0xffdbe7f5),
        ),
      ),
      child: child,
    );
  }

  Widget _lockedPanel(String message) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return _contentPanel(
      Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: dark
                ? const Color(0xffffd76a)
                : const Color(0xff3155d9),
            size: 28,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              message,
              style: TextStyle(
                height: 1.5,
                color: dark
                    ? const Color(0xffd2def0)
                    : const Color(0xff475569),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoLine(
      IconData icon,
      String label,
      ) {
    final dark =
        Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: dark
              ? const Color(0xff9fb8ff)
              : const Color(0xff3155d9),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: dark
                  ? const Color(0xffd2def0)
                  : const Color(0xff475569),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // DURATION
  // ============================================================

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '0:00';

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