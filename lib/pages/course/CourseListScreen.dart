import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:mehnatse_product/pages/widget/CourseHtmlDescription.dart';

import '../../models/course/Course.dart';

class CoursePage extends StatefulWidget {
  const CoursePage({super.key});

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  final CourseController controller = Get.put(
    CourseController(repository: CourseRepository()),
  );

  @override
  void initState() {
    super.initState();
    controller.getCourses();
    // Re-check this account's enrollments whenever the catalogue opens.
    Get.find<MyCoursesController>().refreshCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.courses.isEmpty) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 72),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          ),
        );
      }

      if (controller.courses.isEmpty) {
        return _EmptyCourses(onRetry: controller.refreshCourses);
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final dark = Theme.of(context).brightness == Brightness.dark;
          final width = constraints.maxWidth;
          final columns = width < 650
              ? 1
              : width < 1050
                  ? 2
                  : width < 1280
                      ? 3
                      : 4;
          final gap = width < 620 ? 16.0 : 22.0;
          final horizontal = width < 620 ? 14.0 : width < 900 ? 20.0 : 26.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 26, horizontal, 4),
                child: Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.blue.withOpacity(.20),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find your next course',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: dark ? Colors.white : AppColors.navy,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -.3,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${controller.courses.length} learning paths • Expert-led lessons',
                            style: TextStyle(
                              color: dark ? const Color(0xffcad8ee) : AppColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (controller.isLoading.value)
                      const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 28),
                itemCount: controller.courses.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: gap,
                  mainAxisSpacing: gap,
                  childAspectRatio: width < 620
                      ? 0.80
                      : width < 980
                          ? 0.70
                          : width < 1320
                              ? 0.69
                              : 0.68,
                ),
                itemBuilder: (context, index) {
                  return CourseCard(
                    key: ValueKey(controller.courses[index].id),
                    course: controller.courses[index],
                  );
                },
              ),
            ],
          );
        },
      );
    });
  }
}

class _EmptyCourses extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _EmptyCourses({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: (Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white).withOpacity(.86),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: dark ? const Color(0xff42658b) : AppColors.borderBlue),
            boxShadow: [
              BoxShadow(
                color: AppColors.blue.withOpacity(.10),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                height: 68,
                width: 68,
                decoration: BoxDecoration(
                  color: AppColors.blue.withOpacity(.09),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 32,
                  color: AppColors.blue,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Courses are on the way',
                style: TextStyle(
                  color: dark ? Colors.white : AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We could not find any courses right now. Please try again in a moment.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: dark ? const Color(0xffcad8ee) : AppColors.muted,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Refresh courses'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CourseCard extends StatefulWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard>
    with SingleTickerProviderStateMixin {
  bool isBookmarked = false;
  late final AnimationController _bookmarkController;
  late final Animation<double> _bookmarkScale;

  @override
  void initState() {
    super.initState();
    _bookmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _bookmarkScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.28), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.28, end: 1), weight: 50),
    ]).animate(
      CurvedAnimation(parent: _bookmarkController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _bookmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final cart = Get.find<CartController>();
    final image = ApiConfig.resolveResourceUrl(course.image);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 620;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withOpacity(.13),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: dark ? const Color(0xff0b1c33).withOpacity(.45) : Colors.white.withOpacity(.55),
              blurRadius: 8,
              offset: const Offset(-2, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? const [Color(0xff173454), Color(0xff102b4b)]
                      : [Colors.white.withOpacity(.96), const Color(0xFFEAF5FF).withOpacity(.94)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: dark ? const Color(0xff42658b) : Colors.white.withOpacity(.95),
                  width: 1.4,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (image.isNotEmpty)
                          Image.network(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _CourseImageFallback(),
                          )
                        else
                          _CourseImageFallback(),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(.30),
                                Colors.transparent,
                                Colors.black.withOpacity(.38),
                              ],
                              stops: const [0, .48, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          top: 14,
                          child: _GlassPill(
                            icon: Icons.auto_awesome_rounded,
                            label: course.category.isEmpty
                                ? 'COURSE'
                                : course.category.toUpperCase(),
                          ),
                        ),
                        if (course.isLive)
                          const Positioned(
                            left: 14,
                            bottom: 14,
                            child: _LivePill(),
                          ),
                        Positioned(
                          right: 12,
                          top: 12,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setState(() => isBookmarked = !isBookmarked);
                                _bookmarkController.forward(from: 0);
                              },
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                height: 38,
                                width: 38,
                                decoration: BoxDecoration(
                                  color: (Theme.of(context).brightness == Brightness.dark ? const Color(0xff173454) : Colors.white).withOpacity(.92),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(.8),
                                  ),
                                ),
                                child: ScaleTransition(
                                  scale: _bookmarkScale,
                                  child: Icon(
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    color: AppColors.blue,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 17,
                        13,
                        compact ? 14 : 17,
                        compact ? 13 : 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 30,
                                width: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.blue.withOpacity(.10),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.blue.withOpacity(.12),
                                  ),
                                ),
                                child: Icon(Icons.person_rounded, size: 17,
                                  color: dark ? const Color(0xffcad8ee) : AppColors.navy),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  course.teacherName.trim().isEmpty
                                      ? 'Expert Instructor'
                                      : course.teacherName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: dark ? const Color(0xffcad8ee) : AppColors.navy,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.star_rounded,
                                size: 17,
                                color: AppColors.secondary,
                              ),
                              Text(
                                '4.7',
                                style: TextStyle(
                                  color: dark ? const Color(0xffcad8ee) : AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            course.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: dark ? Colors.white : AppColors.dark,
                              fontSize: compact ? 17 : 18,
                              height: 1.22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.35,
                            ),
                          ),
                          if (course.shortDescription.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            CourseHtmlDescription(
                              html: course.shortDescription,
                              maxHeight: 49,
                              fontSize: 12,
                              lineHeight: 1.35,
                              textColor: dark
                                  ? const Color(0xffcad8ee)
                                  : AppColors.muted,
                            ),
                          ],
                          const Spacer(),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 15,
                                color: AppColors.blue,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  course.durationDays > 0
                                      ? '${course.durationDays} days access'
                                      : 'Lifetime learning',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: dark ? const Color(0xffcad8ee) : AppColors.muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Obx(() {
                                final purchases = Get.find<MyCoursesController>();
                                final purchased = purchases.purchasedCourseIds.contains(course.id);
                                if (purchases.isLoading.value) {
                                  return Text(
                                    'Checking...',
                                    style: TextStyle(
                                      color: dark ? const Color(0xffcad8ee) : AppColors.muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  );
                                }
                                if (purchased) {
                                  return const Text(
                                    'Purchased',
                                    style: TextStyle(
                                      color: Color(0xff16a36a),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  );
                                }
                                return Text(
                                  '₹${course.price.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: dark ? const Color(0xffffd76a) : AppColors.navy,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 11),
                          SizedBox(
                            height: 43,
                            width: double.infinity,
                            child: Obx(() {
                              final purchases = Get.find<MyCoursesController>();
                              final purchased = purchases.purchasedCourseIds.contains(course.id);
                              final checkingPurchase = purchases.isLoading.value;
                              final added = cart.containsCourse(course.id);
                              return ElevatedButton(
                                onPressed: checkingPurchase ? null : () {
                                  if (purchased) {
                                    final userId = purchases.userId.value;
                                    if (userId > 0) {
                                      Get.toNamed(
                                        AppRoutes.courseDetails,
                                        arguments: {
                                          'courseId': course.id,
                                          'userId': userId,
                                        },
                                      );
                                    } else {
                                      Get.toNamed(AppRoutes.myCourses);
                                    }
                                  } else if (added) {
                                    Get.toNamed(AppRoutes.checkout);
                                  } else {
                                    onEnrollClick(course);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.blue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shadowColor: AppColors.blue.withOpacity(.30),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        checkingPurchase
                                            ? 'Checking purchase...'
                                            : purchased
                                            ? 'Continue Learning'
                                            : added
                                                ? 'Added to Cart • Go to Checkout'
                                                : 'Enroll Now',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Icon(
                                      checkingPurchase
                                          ? Icons.sync_rounded
                                          : purchased
                                          ? Icons.verified_rounded
                                          : added
                                              ? Icons.shopping_cart_checkout_rounded
                                              : Icons.arrow_forward_rounded,
                                      size: 17,
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> onEnrollClick(Course course) async {
    final purchases = Get.find<MyCoursesController>();
    if (purchases.purchasedCourseIds.contains(course.id)) {
      Get.toNamed(AppRoutes.myCourses);
      return;
    }
    await Get.find<CartController>().addCourseAndCheckout(course);
  }
}

class _CourseImageFallback extends StatelessWidget {
  const _CourseImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A3D86), Color(0xFF1687E8), Color(0xFF6BCBFF)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -20,
            top: -35,
            child: Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(.10),
              ),
            ),
          ),
          const Icon(Icons.menu_book_rounded, color: Colors.white, size: 58),
        ],
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _GlassPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 180),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.20),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(.50)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 13),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: .55,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE53955),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53955).withOpacity(.38),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: Colors.white),
          SizedBox(width: 6),
          Text(
            'LIVE NOW',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: .7,
            ),
          ),
        ],
      ),
    );
  }
}
