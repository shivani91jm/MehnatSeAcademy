import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/models/course/MyCourse.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class MyCoursesView extends GetView<MyCoursesController> {
  const MyCoursesView({super.key});

  static const _navy = Color(0xff092b70);
  static const _blue = Color(0xff0875ee);
  static const _muted = Color(0xff647b98);
  Color _headingColor(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? Colors.white : _navy;
  Color _bodyColor(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? const Color(0xffcad8ee) : _muted;

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'My Courses',
      glassContent: false,
      content: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final horizontalPadding = width < 600
              ? 16.0
              : width < 1024
                  ? 24.0
                  : 48.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  24,
                  horizontalPadding,
                  42,
                ),
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return _loadingState(context, width);
                  }
                  if (!controller.isAuthenticated.value) {
                    return _signInState(context);
                  }
                  if (controller.errorMessage.value.isNotEmpty &&
                      controller.enrolledCourses.isEmpty) {
                    return _errorState(context);
                  }
                  if (controller.enrolledCourses.isEmpty) {
                    return _emptyState(context);
                  }
                  return _courseContent(context, width);
                }),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _courseContent(BuildContext context, double width) {
    final columns = width < 600 ? 1 : width < 1024 ? 2 : 3;
    final courses = controller.filteredCourses;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 14,
          spacing: 18,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your learning space',
                  style: TextStyle(
                    color: _headingColor(context),
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${controller.enrolledCourses.length} enrolled • '
                  '${controller.inProgressCount} in progress • '
                  '${controller.completedCount} completed',
                  style: TextStyle(color: _bodyColor(context), fontSize: 13),
                ),
              ],
            ),
            SizedBox(
              width: width < 600 ? double.infinity : 340,
              child: TextField(
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search your courses',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white.withOpacity(.82),
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xffd9e8fa)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xffd9e8fa)),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: MyCoursesController.filters.map((filter) {
            return Obx(() {
              final selected = controller.selectedFilter.value == filter;
              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                onSelected: (_) => controller.setFilter(filter),
                selectedColor: _blue,
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : _headingColor(context),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: selected ? _blue : const Color(0xffd9e8fa),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              );
            });
          }).toList(),
        ),
        const SizedBox(height: 22),
        if (courses.isEmpty)
          _noMatches(context)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: courses.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 18,
              mainAxisSpacing: 18,
              mainAxisExtent: 408,
            ),
            itemBuilder: (context, index) => _courseCard(context, courses[index]),
          ),
      ],
    );
  }

  Widget _courseCard(BuildContext context, PurchaseCourses course) {
    final progress = MyCoursesController.progressOf(course);
    final isCompleted = progress >= 100;
    final isExpired = course.expired == true;
    final instructor = (course.teacherName ?? '').trim();
    final batch = (course.batchName ?? '').trim();
    final purchasedAt = (course.purchasedAt ?? '').trim();
    final expiresAt = (course.expiresAt ?? '').trim();
    final validity = expiresAt.isNotEmpty
        ? 'Valid until $expiresAt'
        : course.remainingDays != null
            ? '${course.remainingDays} days remaining'
            : '';

    return Container(
      decoration: BoxDecoration(
        color: (Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white).withOpacity(.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff42658b) : const Color(0xffdceaff)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff1b5aa6).withOpacity(.08),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2.15,
                  child: _courseImage(context, course.image),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _statusPill(
                    context,
                    'PURCHASED',
                    const Color(0xff087443),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title ?? 'Course',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _headingColor(context),
                        fontSize: 16,
                        height: 1.25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if ((course.description ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        _plainDescription(course.description!),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _bodyColor(context),
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (purchasedAt.isNotEmpty || validity.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          if (purchasedAt.isNotEmpty)
                            _courseMeta(context, Icons.verified_outlined, 'Purchased $purchasedAt'),
                          if (validity.isNotEmpty)
                            _courseMeta(context, Icons.schedule_rounded, validity),
                        ],
                      ),
                    ],
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(Icons.person_outline_rounded,
                            size: 15, color: _bodyColor(context)),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            instructor.isEmpty ? 'Instructor details unavailable' : instructor,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: _bodyColor(context), fontSize: 11),
                          ),
                        ),
                        if (batch.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              batch,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _blue,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Course progress',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${progress.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress / 100,
                        minHeight: 7,
                        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xff29496c) : const Color(0xffe7eff9),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isCompleted ? const Color(0xff16a36a) : _blue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      width: double.infinity,
                      height: 43,
                      child: ElevatedButton.icon(
                        onPressed: isExpired ? null : () => controller.openCourse(course),
                        icon: Icon(
                          isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded,
                          size: 19,
                        ),
                        label: Text(
                          isExpired
                              ? 'Course Expired'
                              : progress > 0
                                  ? 'Continue Learning'
                                  : 'Start Course',
                          maxLines: 1,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _blue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: const Color(0xffcbd5e1),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _plainDescription(String value) {
    return value
        .replaceAll(RegExp(r'<br\\s*/?>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'</p\\s*>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\\s+'), ' ')
        .trim();
  }

  Widget _courseMeta(BuildContext context, IconData icon, String value) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: _bodyColor(context)),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );

  Widget _courseImage(BuildContext context, String? image) {
    final source = (image ?? '').trim();
    if (source.isEmpty) return _imageFallback(context);
    final url = ApiConfig.resolveResourceUrl(source);
    if (url.isEmpty) return _imageFallback(context);
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _imageFallback(context),
    );
  }

  Widget _imageFallback(BuildContext context) => Container(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff29496c) : const Color(0xffeaf3ff),
        alignment: Alignment.center,
        child: const Icon(Icons.menu_book_rounded, size: 42, color: _blue),
      );

  Widget _statusPill(BuildContext context, String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: (Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white).withOpacity(.94),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 9,
            letterSpacing: .5,
            fontWeight: FontWeight.w900,
          ),
        ),
      );

  Widget _loadingState(BuildContext context, double width) {
    final columns = width < 600 ? 1 : width < 1024 ? 2 : 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Courses',
          style: TextStyle(color: _navy, fontSize: 25, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: columns * 2,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            mainAxisExtent: 360,
          ),
          itemBuilder: (_, __) => Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white.withOpacity(.75),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff42658b) : const Color(0xffdceaff)),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff29496c) : const Color(0xffe8f0fa),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Container(height: 13, width: 180, color: const Color(0xffe8f0fa)),
                const SizedBox(height: 9),
                Container(height: 10, width: 120, color: const Color(0xffeef3f9)),
                const Spacer(),
                const LinearProgressIndicator(minHeight: 5),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _signInState(BuildContext context) => _statePanel(
        context,
        icon: Icons.lock_person_outlined,
        title: 'Sign in to view your courses',
        message: 'Your purchased and enrolled courses will appear here after you sign in.',
        actionText: 'Login to Continue',
        onPressed: controller.openLogin,
      );

  Widget _emptyState(BuildContext context) => _statePanel(
        context,
        icon: Icons.menu_book_outlined,
        title: "You haven't purchased any courses yet",
        message: 'Explore the course library and choose a learning path to get started.',
        actionText: 'Explore Courses',
        onPressed: () => Get.toNamed(AppRoutes.courses),
      );

  Widget _errorState(BuildContext context) => _statePanel(
        context,
        icon: Icons.cloud_off_outlined,
        title: 'Could not load your courses',
        message: controller.errorMessage.value,
        actionText: 'Retry',
        onPressed: controller.refreshCourses,
      );

  Widget _noMatches(BuildContext context) => _statePanel(
        context,
        icon: Icons.search_off_rounded,
        title: 'No matching courses',
        message: 'Try another search term or choose a different status filter.',
        actionText: 'Clear filters',
        onPressed: () {
          controller.setSearchQuery('');
          controller.setFilter('All');
        },
      );

  Widget _statePanel(BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
    required String actionText,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: (Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white).withOpacity(.86),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xffdceaff)),
          boxShadow: [
            BoxShadow(
              color: _blue.withOpacity(.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? const Color(0xff29496c) : const Color(0xffeaf3ff),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _blue, size: 30),
            ),
            const SizedBox(height: 17),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _navy,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: _bodyColor(context), height: 1.5, fontSize: 13),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: Text(
                  actionText,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
