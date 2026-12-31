import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/controller/CourseControllerl.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/core/url_launcher_helper.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/pages/widget/AcademyHeader.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';
import 'package:mehnatse_product/repositories/CourseRepository.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const navy = Color(0xff092b70);
  static const blue = Color(0xff086fe8);
  static const deepBlue = Color(0xff0645b5);
  static const slate = Color(0xff496481);
  static const borderBlue = Color(0xffc5e3ff);
  static const surfaceTint = Color(0xfff4f9ff);
  static const surfaceTintEnd = Color(0xffe7f2ff);

  CourseController _ensureCourseController() {
    if (Get.isRegistered<CourseController>()) {
      return Get.find<CourseController>();
    }
    return Get.put(CourseController(repository: CourseRepository()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Theme.of(context).brightness == Brightness.dark
                ? const AnimatedBlueBackground()
                : Image.asset('assets/images/home_bg.png', fit: BoxFit.cover),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final mobile = c.maxWidth < 650;
                final tablet = c.maxWidth >= 650 && c.maxWidth < 1050;
                final pad = mobile
                    ? 16.0
                    : tablet
                    ? 24.0
                    : 48.0;

                return SingleChildScrollView(
                  controller: controller.scrollController,
                  key: const PageStorageKey('home-scroll'),
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: pad,
                          vertical: 14,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1280),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const AcademyHeader(),
                            const SizedBox(height: 28),
                            _hero(mobile),
                            const SizedBox(height: 40),
                            _courses(mobile, tablet),
                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const WebsiteFooter(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Hero Section
  // ---------------------------------------------------------------------------

  Widget _hero(bool mobile) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderBlue),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 15, color: blue),
              SizedBox(width: 6),
              Text(
                DemoMode.enabled ? 'DEMO ENVIRONMENT' : 'LEARN • PRACTICE • ACHIEVE',
                style: TextStyle(
                  color: blue,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Your Hard Work,\nOur Success.',
          style: TextStyle(
            fontSize: mobile ? 36 : 54,
            height: 1.05,
            fontWeight: FontWeight.w900,
            color: navy,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Build confidence with expert-led courses, engaging lessons and live learning.',
          style: TextStyle(fontSize: 16, height: 1.55, color: slate),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _primaryCta(
              label: 'Explore Courses',
              icon: Icons.arrow_forward_rounded,
              expand: mobile,
              onTap: () => Get.toNamed(AppRoutes.courses),
            ),
            _secondaryCta(
              label: 'Explore Live Classes',
              icon: Icons.groups_rounded,
              expand: mobile,
              onTap: () => Get.toNamed(AppRoutes.liveLobby),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );

    final illustration = SizedBox(
      height: mobile ? 240 : 380,
      child: _FloatHero(
        child: SvgPicture.asset(
          'assets/images/academy_hero.svg',
          fit: BoxFit.contain,
        ),
      ),
    );

    return FadeTransition(
      opacity: controller.fadeAnimation,
      child: SlideTransition(
        position: controller.slideAnimation,
        child: mobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [copy, const SizedBox(height: 20), illustration],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: copy),
                  const SizedBox(width: 24),
                  Expanded(flex: 5, child: illustration),
                ],
              ),
      ),
    );
  }

  Widget _courses(bool mobile, bool tablet) {
    final courseCtrl = _ensureCourseController();
    final columns = mobile
        ? 1
        : tablet
        ? 2
        : 4;
    final extent = mobile
        ? 396.0
        : tablet
        ? 404.0
        : 410.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.all(mobile ? 16 : 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                surfaceTint.withValues(alpha: 0.84),
                surfaceTintEnd.withValues(alpha: 0.72),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DemoMode.enabled ? 'Demo Courses' : 'Popular Courses',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: navy,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Structured CS & exam prep with PYQs, notes, and mentor support.',
                          style: TextStyle(fontSize: 14, color: slate),
                        ),
                      ],
                    ),
                  ),
                  if (!mobile)
                    TextButton.icon(
                      onPressed: courseCtrl.getCourses,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Refresh'),
                      style: TextButton.styleFrom(
                        foregroundColor: blue,
                        textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Obx(() {
                if (courseCtrl.errorMessage.value.isNotEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderBlue),
                    ),
                    child: Column(
                      children: [
                        Text(
                          courseCtrl.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xffb42318),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: courseCtrl.getCourses,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (courseCtrl.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 34),
                    child: Center(child: CircularProgressIndicator(color: blue)),
                  );
                }

                if (courseCtrl.courses.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderBlue),
                    ),
                    child: Column(children: [
                      const Icon(Icons.menu_book_outlined, size: 38, color: blue),
                      const SizedBox(height: 10),
                      const Text('No courses have been published yet.', textAlign: TextAlign.center,
                        style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(onPressed: courseCtrl.getCourses,
                        icon: const Icon(Icons.refresh_rounded), label: const Text('Refresh courses')),
                    ]),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: courseCtrl.courses.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: extent,
                  ),
                  itemBuilder: (_, i) => _DynamicCourseCard(
                    course: courseCtrl.courses[i],
                    index: i,
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Stats Banner

  // ---------------------------------------------------------------------------

  // ---------------------------------------------------------------------------
  // ---------------------------------------------------------------------------

  // ---------------------------------------------------------------------------
  // Responsive Footer
  // ---------------------------------------------------------------------------

  // ignore: unused_element
  Widget _footer(bool mobile, bool tablet) {
    final horizontalPad = mobile
        ? 18.0
        : tablet
        ? 32.0
        : 54.0;

    const brandCol = _FooterBrandColumn();
    const quickLinksCol = _FooterLinksColumn(
      title: 'Quick Links',
      links: [
        'Home',
        'All Courses',
        'Live Classes',
        'Mock Tests',
        'Free Notes',
      ],
    );
    const supportLegalCol = _FooterLinksColumn(
      title: 'Support & Legal',
      links: [
        'About Us',
        'Contact Support',
        'Privacy Policy',
        'Terms & Conditions',
        'Refund Policy',
      ],
    );
    const newsletterCol = _FooterNewsletterColumn();

    final Widget columnsLayout;
    if (mobile) {
      columnsLayout = const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          brandCol,
          SizedBox(height: 26),
          quickLinksCol,
          SizedBox(height: 22),
          supportLegalCol,
          SizedBox(height: 22),
          newsletterCol,
        ],
      );
    } else if (tablet) {
      columnsLayout = const Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: brandCol),
              SizedBox(width: 32),
              Expanded(child: quickLinksCol),
            ],
          ),
          SizedBox(height: 30),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: supportLegalCol),
              SizedBox(width: 32),
              Expanded(child: newsletterCol),
            ],
          ),
        ],
      );
    } else {
      columnsLayout = const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: brandCol),
          SizedBox(width: 28),
          Expanded(flex: 2, child: quickLinksCol),
          SizedBox(width: 28),
          Expanded(flex: 2, child: supportLegalCol),
          SizedBox(width: 28),
          Expanded(flex: 4, child: newsletterCol),
        ],
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [surfaceTint, surfaceTintEnd],
        ),
        border: Border(
          top: BorderSide(color: borderBlue.withValues(alpha: 0.9), width: 1.2),
        ),
      ),
      padding: EdgeInsets.fromLTRB(horizontalPad, 40, horizontalPad, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          columnsLayout,
          const SizedBox(height: 34),
          Divider(color: navy.withValues(alpha: 0.14), height: 1),
          const SizedBox(height: 18),
          mobile
              ? const Column(
                  children: [
                    Text(
                      '© 2026 MehnatSe Academy. All rights reserved.',
                      style: TextStyle(
                        fontSize: 13,
                        color: slate,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Made with ❤️ for Students',
                      style: TextStyle(
                        fontSize: 13,
                        color: navy,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '© 2026 MehnatSe Academy. All rights reserved.',
                      style: TextStyle(
                        fontSize: 13,
                        color: slate,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Made with ❤️ for Students',
                      style: TextStyle(
                        fontSize: 13,
                        color: navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CTA Helpers
  // ---------------------------------------------------------------------------

  Widget _primaryCta({
    required String label,
    required VoidCallback onTap,
    IconData? icon,
    bool expand = false,
  }) {
    return _HoverScaleButton(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [blue, deepBlue]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: blue.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, color: Colors.white, size: 18),
            ],
          ],
        ),
      ),
    );
  }

  Widget _secondaryCta({
    required String label,
    required VoidCallback onTap,
    IconData? icon,
    bool expand = false,
  }) {
    return _HoverScaleButton(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: blue.withValues(alpha: 0.35), width: 1.4),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: navy, size: 18),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Trust Badge Row
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// Floating Hero Animation
// -----------------------------------------------------------------------------

class _FloatHero extends StatefulWidget {
  final Widget child;
  const _FloatHero({required this.child});

  @override
  State<_FloatHero> createState() => _FloatHeroState();
}

class _FloatHeroState extends State<_FloatHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, -8 * _c.value), child: child),
      child: widget.child,
    );
  }
}

// -----------------------------------------------------------------------------
// Dynamic Glassmorphic Course Card
// -----------------------------------------------------------------------------

class _DynamicCourseCard extends StatefulWidget {
  final dynamic course;
  final int index;

  const _DynamicCourseCard({required this.course, required this.index});

  @override
  State<_DynamicCourseCard> createState() => _DynamicCourseCardState();
}

class _DynamicCourseCardState extends State<_DynamicCourseCard> {
  bool _hovered = false;
  bool _bookmarked = false;

  String _resolveImage(dynamic raw) =>
      ApiConfig.resolveResourceUrl((raw ?? '').toString());

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    final title = (c.title ?? c.name ?? 'Course').toString();
    final shortDescription = (c.shortDescription ?? '').toString().trim();
    final category = (c.category ?? 'General').toString();
    final instructor = (c.teacherName ?? 'Instructor').toString();
    final priceNum = double.tryParse('${c.price ?? 0}') ?? 0;
    final imageUrl = _resolveImage(c.image);
    final isBestseller = widget.index.isEven;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: _hovered ? 0.94 : 0.80),
              HomeView.surfaceTint.withValues(alpha: _hovered ? 0.86 : 0.66),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: _hovered
                ? HomeView.blue.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.92),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: HomeView.blue.withValues(alpha: _hovered ? 0.16 : 0.08),
              blurRadius: _hovered ? 22 : 14,
              offset: Offset(0, _hovered ? 10 : 6),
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
                  SizedBox(
                    height: 145,
                    width: double.infinity,
                    child: imageUrl.isEmpty
                        ? Container(
                            color: HomeView.surfaceTintEnd,
                            child: const Icon(
                              Icons.menu_book_rounded,
                              size: 40,
                              color: HomeView.blue,
                            ),
                          )
                        : Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: HomeView.surfaceTintEnd,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                size: 38,
                                color: HomeView.slate,
                              ),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: isBestseller
                            ? const LinearGradient(
                                colors: [HomeView.navy, HomeView.blue],
                              )
                            : null,
                        color: isBestseller
                            ? null
                            : Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isBestseller ? Colors.white : HomeView.blue,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => setState(() => _bookmarked = !_bookmarked),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _bookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: _bookmarked ? HomeView.blue : HomeView.navy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: HomeView.navy,
                          height: 1.2,
                        ),
                      ),
                      if (shortDescription.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Text(
                          shortDescription,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: HomeView.slate,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 15,
                            color: HomeView.blue,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              instructor,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: HomeView.slate,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        '₹${priceNum.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: HomeView.deepBlue,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: Obx(() {
                          final cart = Get.find<CartController>();
                          final purchases = Get.find<MyCoursesController>();
                          final courseId = int.tryParse('${c.id ?? 0}') ?? 0;
                          final purchased = purchases.purchasedCourseIds.contains(courseId);
                          final added = cart.containsCourse(courseId);
                          return ElevatedButton.icon(
                            onPressed: () {
                              if (purchased) {
                                Get.toNamed(AppRoutes.myCourses);
                              } else if (added) {
                                Get.toNamed(AppRoutes.checkout);
                              } else if (c is Course) {
                                cart.addCourseAndCheckout(c);
                              } else {
                                Get.snackbar('Course unavailable',
                                    'This course could not be added to your cart.');
                              }
                            },
                            icon: Icon(
                              purchased
                                  ? Icons.verified_rounded
                                  : added
                                      ? Icons.shopping_cart_checkout_rounded
                                      : Icons.bolt_rounded,
                              size: 18,
                            ),
                            label: Text(
                              purchased
                                  ? 'Go to Course'
                                  : added
                                      ? 'Added to Cart • Go to Checkout'
                                      : 'Enroll Now',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: HomeView.blue,
                              foregroundColor: Colors.white,
                              elevation: _hovered ? 4 : 1,
                              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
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
    );
  }
}

// -----------------------------------------------------------------------------
// Stats Tile & Data
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// Footer Sub-Widgets
// -----------------------------------------------------------------------------

class _FooterBrandColumn extends StatelessWidget {
  const _FooterBrandColumn();

  @override
  Widget build(BuildContext context) {
    const socials = [
      (
        'Instagram',
        Icons.camera_alt_rounded,
        'https://www.instagram.com/mehnatse36/',
      ),
      (
        'Facebook',
        Icons.facebook_rounded,
        'https://www.facebook.com/profile.php?id=61591003143933',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: SvgPicture.asset(
            'assets/images/academy_logo.svg',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Empowering Computer Science & competitive exam students with structured mentorship, PYQs, and live practice.',
          style: TextStyle(fontSize: 13.5, height: 1.55, color: HomeView.slate),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final s in socials)
              Tooltip(
                message: s.$1,
                child: InkWell(
                  onTap: () async {
                    final opened = await openExternalUrl(Uri.parse(s.$3));
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Could not open this social link.'),
                        ),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(11),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: HomeView.borderBlue),
                    ),
                    child: Icon(s.$2, size: 18, color: HomeView.navy),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FooterLinksColumn extends StatelessWidget {
  final String title;
  final List<String> links;

  const _FooterLinksColumn({required this.title, required this.links});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: HomeView.navy,
          ),
        ),
        const SizedBox(height: 12),
        for (final label in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: HomeView.slate,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FooterNewsletterColumn extends StatefulWidget {
  const _FooterNewsletterColumn();

  @override
  State<_FooterNewsletterColumn> createState() =>
      _FooterNewsletterColumnState();
}

class _FooterNewsletterColumnState extends State<_FooterNewsletterColumn> {
  final _emailCtrl = TextEditingController();
  bool _subscribed = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      Get.snackbar(
        'Invalid Email',
        'Please enter a valid email address.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() => _subscribed = true);
    _emailCtrl.clear();
    Get.snackbar(
      'Subscribed',
      'You are now subscribed to MehnatSe Academy updates.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Stay Updated',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: HomeView.navy,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Get exam alerts, free notes, and batch launches straight to your inbox.',
          style: TextStyle(fontSize: 13, height: 1.45, color: HomeView.slate),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: HomeView.navy, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: HomeView.slate,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: HomeView.borderBlue),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: HomeView.blue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeView.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              child: Text(
                _subscribed ? 'Joined' : 'Subscribe',
                softWrap: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.campaign_rounded, size: 17),
          label: const Text('Get Updates on Telegram / WhatsApp'),
          style: OutlinedButton.styleFrom(
            foregroundColor: HomeView.navy,
            backgroundColor: Colors.white.withValues(alpha: 0.78),
            side: BorderSide(color: HomeView.navy.withValues(alpha: 0.25)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            textStyle: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Hover / Press Micro-Interaction Wrapper
// -----------------------------------------------------------------------------

class _HoverScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _HoverScaleButton({required this.child, required this.onTap});

  @override
  State<_HoverScaleButton> createState() => _HoverScaleButtonState();
}

class _HoverScaleButtonState extends State<_HoverScaleButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? 0.97 : (_hovered ? 1.02 : 1.0);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 140),
          child: widget.child,
        ),
      ),
    );
  }
}
