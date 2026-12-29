import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class HeaderAuthController extends GetxController {
  final isLoggedIn = false.obs;
  final profileName = ''.obs;
  final AuthRepository _authRepository = AuthRepository();

  Future<void> refreshSession() async {
    final loggedIn = await _authRepository.isLoggedIn();
    isLoggedIn.value = loggedIn;
    if (!loggedIn) {
      profileName.value = '';
      return;
    }
    final profile = await _authRepository.sessionProfile();
    profileName.value = (profile['name'] ?? '').trim();
  }

  Future<void> logout() async {
    if (Get.isRegistered<CartController>()) {
      await Get.find<CartController>().clearForLogout();
    }
    await _authRepository.clearSession();
    isLoggedIn.value = false;
    profileName.value = '';
    if (Get.isRegistered<MyCoursesController>()) {
      Get.find<MyCoursesController>().clearPurchasedState();
    }
    Get.offAllNamed(AppRoutes.home);
  }
}

class AcademyHeader extends StatefulWidget {
  const AcademyHeader({super.key});

  @override
  State<AcademyHeader> createState() => _AcademyHeaderState();
}

class _AcademyHeaderState extends State<AcademyHeader> {
  static const navy = Color(0xff092b70);
  static const blue = Color(0xff0066ff);
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _surface => _isDark ? const Color(0xcc071a35) : Colors.white.withOpacity(.88);
  Color get _primaryText => _isDark ? const Color(0xfff4f7ff) : navy;
  Color get _secondaryText => _isDark ? const Color(0xffcad8ee) : blue;
  Color get _border => _isDark ? const Color(0x665e91c8) : Colors.white.withOpacity(.95);

  late final HomeController controller;
  late final HeaderAuthController authController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
    authController = Get.isRegistered<HeaderAuthController>()
        ? Get.find<HeaderAuthController>()
        : Get.put(HeaderAuthController());
    authController.refreshSession();
  }

  @override
  Widget build(BuildContext context) {
    controller.syncSelectedNav(Get.currentRoute);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final mobile = width < 650;
        final tablet = width >= 650 && width < 1050;
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 68),
              padding: EdgeInsets.symmetric(
                horizontal: mobile ? 8 : tablet ? 14 : 22,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _border, width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(.10),
                    blurRadius: 20,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (mobile)
                    Expanded(child: _brand(mobile: true, tablet: false))
                  else
                    _brand(mobile: false, tablet: tablet),
                  if (!mobile) const Spacer(),
                  if (!mobile) ...[
                    _navigation(tablet),
                    SizedBox(width: tablet ? 7 : 14),
                  ],
                  _cartAction(mobile ? 34 : 39),
                  SizedBox(width: mobile ? 4 : 8),
                  _actionButton(
                    icon: Icons.search_rounded,
                    tooltip: 'Search',
                    size: mobile ? 34 : 39,
                    onTap: _openSearch,
                  ),
                  SizedBox(width: mobile ? 4 : 8),
                  _actionButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Notifications',
                    size: mobile ? 34 : 39,
                    onTap: _openNotifications,
                  ),
                  SizedBox(width: mobile ? 3 : 10),
                  if (tablet) ...[
                    _profileArea(true),
                    const SizedBox(width: 8),
                  ],
                  if (mobile || tablet)
                    _menuButton(mobile ? 36 : 40)
                  else
                    _profileArea(false),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _brand({required bool mobile, required bool tablet}) {
    final logoSize = mobile ? 34.0 : tablet ? 38.0 : 48.0;
    return Row(
      mainAxisSize: mobile ? MainAxisSize.max : MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset(
            'assets/images/logo.jpeg',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => CircleAvatar(
              radius: logoSize / 2,
              backgroundColor: const Color(0xffeaf3ff),
              child: Icon(Icons.school_rounded, color: _primaryText, size: 20),
            ),
          ),
        ),
        SizedBox(width: mobile ? 6 : 9),
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: mobile ? 130 : tablet ? 120 : 245,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mobile ? 'MEHNAT SE' : 'MEHNAT SE ACADEMY',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: mobile ? 13 : tablet ? 12 : 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: mobile ? .35 : 1,
                  ),
                ),
                if (!mobile)
                  Text(
                    'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _navigation(bool tablet) {
    final items = tablet
        ? const ['Home', 'Courses', 'Tests']
        : const ['Home', 'Courses', 'Live Classes', 'Tests', 'About'];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xff173454) : const Color(0xffedf6ff),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _isDark ? const Color(0xff5e91c8) : Colors.white),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          return Obx(() {
            final selected = controller.selectedNav.value == item;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: InkWell(
                borderRadius: BorderRadius.circular(25),
                onTap: () => _navigate(item),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: tablet ? 8 : 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? blue : Colors.transparent,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    item,
                    maxLines: 1,
                    style: TextStyle(
                      color: selected ? Colors.white : _primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: tablet ? 10 : 12,
                    ),
                  ),
                ),
              ),
            );
          });
        }).toList(),
      ),
    );
  }

  Widget _cartAction(double size) {
    final cart = Get.find<CartController>();
    return Obx(() {
      final count = cart.items.length;
      return Tooltip(
        message: 'Shopping cart',
        child: Material(
          color: _isDark ? const Color(0xff173454) : Colors.white,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: () => Get.toNamed(AppRoutes.checkout),
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      color: _primaryText, size: size <= 34 ? 19 : 21),
                  if (count > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: const BoxDecoration(
                          color: Color(0xfff4b400),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          count > 99 ? '99+' : '$count',
                          style: const TextStyle(
                            color: navy,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _actionButton({
    required IconData icon,
    required String tooltip,
    required double size,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surface,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: _primaryText, size: size <= 34 ? 19 : 21),
          ),
        ),
      ),
    );
  }

  Widget _menuButton(double size) => Material(
        color: _isDark ? const Color(0xff173454) : const Color(0xffedf6ff),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _openNavigationSheet,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(Icons.menu_rounded, color: _primaryText, size: 24),
          ),
        ),
      );

  Widget _profileArea(bool compact) {
    return Obx(() {
      if (!authController.isLoggedIn.value) {
        return ElevatedButton(
          onPressed: () => _goToAuth(AppRoutes.login),
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: 12),
            shape: const StadiumBorder(),
          ),
          child: Text(
            compact ? 'Login' : 'Login / Sign Up',
            maxLines: 1,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        );
      }
      final name = authController.profileName.value.trim();
      return PopupMenuButton<String>(
        tooltip: 'Student profile',
        padding: EdgeInsets.zero,
        onSelected: _onProfileAction,
        color: _isDark ? const Color(0xff102b4b) : Colors.white,
        itemBuilder: (_) => [
          PopupMenuItem(value: 'profile', child: Text('My Profile', style: TextStyle(color: _primaryText))),
          PopupMenuItem(value: 'settings', child: Text('Profile Settings', style: TextStyle(color: _primaryText))),
          PopupMenuItem(value: 'myCourses', child: Text('My Courses', style: TextStyle(color: _primaryText))),
          PopupMenuItem(value: 'live', child: Text('Live Classes', style: TextStyle(color: _primaryText))),
          PopupMenuItem(value: 'logout', child: Text('Logout', style: TextStyle(color: _primaryText))),
        ],
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xffdcecff),
              child: Icon(Icons.person, color: _primaryText, size: 19),
            ),
            if (!compact) ...[
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 145),
                child: Text(
                  'Welcome, ${name.isEmpty ? 'Student' : name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: _secondaryText, size: 18),
            ],
          ],
        ),
      );
    });
  }

  void _onProfileAction(String value) async {
    switch (value) {
      case 'profile':
        Get.toNamed(AppRoutes.profile);
        break;
      case 'settings':
        Get.toNamed(AppRoutes.profileSettings);
        break;
      case 'myCourses':
        Get.toNamed(AppRoutes.myCourses);
        break;
      case 'live':
        Get.toNamed(AppRoutes.liveLobby);
        break;
      case 'logout':
        await authController.logout();
        break;
    }
  }

  void _goToAuth(String route) {
    Get.toNamed(route)?.then((_) => authController.refreshSession());
  }

  void _navigate(String item) {
    controller.selectNav(item);
    switch (item) {
      case 'Home':
        Get.toNamed(AppRoutes.home);
        break;
      case 'Courses':
        Get.toNamed(AppRoutes.courses);
        break;
      case 'Live Classes':
        Get.toNamed(AppRoutes.liveLobby);
        break;
      case 'Tests':
        Get.toNamed(AppRoutes.tests);
        break;
      case 'About':
        Get.toNamed(AppRoutes.about);
        break;
    }
  }

  void _openNavigationSheet() {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(Get.context!).height * .82,
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: _isDark ? const Color(0xff102b4b) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xffd5e3f2),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() => ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xffe7f2ff),
                        child: Icon(Icons.person_outline, color: blue),
                      ),
                      title: Text(
                        authController.isLoggedIn.value
                            ? 'Welcome, ${authController.profileName.value.isEmpty ? 'Student' : authController.profileName.value}'
                            : 'Welcome to Mehnat Se Academy',
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(authController.isLoggedIn.value
                          ? 'Your student account'
                          : 'Login or create an account'),
                    )),
                const Divider(),
                for (final item in const [
                  'Home',
                  'Courses',
                  'Live Classes',
                  'Tests',
                  'About',
                ])
                  Obx(() => ListTile(
                        minLeadingWidth: 28,
                        leading: Icon(Icons.school_outlined, color: _secondaryText),
                        title: Text(item),
                        trailing: controller.selectedNav.value == item
                            ? Icon(Icons.check_circle, color: _secondaryText)
                            : null,
                        onTap: () {
                          Get.back();
                          _navigate(item);
                        },
                      )),
                ListTile(
                  minLeadingWidth: 28,
                  leading: Icon(Icons.shopping_cart_outlined, color: _secondaryText),
                  title: Obx(() => Text('Cart (${Get.find<CartController>().itemCount})')),
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.checkout);
                  },
                ),
                Obx(() => authController.isLoggedIn.value
                    ? ListTile(
                        minLeadingWidth: 28,
                        leading: Icon(Icons.menu_book_outlined, color: _secondaryText),
                        title: const Text('My Courses'),
                        onTap: () {
                          Get.back();
                          Get.toNamed(AppRoutes.myCourses);
                        },
                      )
                    : const SizedBox.shrink()),
                const Divider(),
                Obx(() => ListTile(
                      leading: Icon(
                        authController.isLoggedIn.value
                            ? Icons.logout
                            : Icons.login,
                        color: authController.isLoggedIn.value ? Colors.redAccent : _secondaryText,
                      ),
                      title: Text(authController.isLoggedIn.value
                          ? 'Logout'
                          : 'Login / Sign Up'),
                      onTap: () {
                        Get.back();
                        if (authController.isLoggedIn.value) {
                          authController.logout();
                        } else {
                          _goToAuth(AppRoutes.login);
                        }
                      },
                    )),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _openSearch() {
    final query = ''.obs;
    Get.dialog(
      AlertDialog(
        title: const Text('Search Academy'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Courses, live classes, tests',
                ),
                onChanged: (value) => query.value = value,
              ),
              const SizedBox(height: 12),
              Obx(() {
                final q = query.value.trim().toLowerCase();
                const data = [
                  'Android App Development',
                  'UPSC General Studies',
                  'Mathematics Revision',
                  'Quantitative Aptitude Quiz',
                ];
                final matches = q.isEmpty
                    ? data
                    : data.where((item) => item.toLowerCase().contains(q)).toList();
                return SizedBox(
                  height: 180,
                  child: matches.isEmpty
                      ? const Center(child: Text('No matches'))
                      : ListView(
                          children: matches
                              .map((item) => ListTile(
                                    title: Text(item),
                                    onTap: () {
                                      Get.back();
                                      _navigate(item.contains('Quiz') ||
                                              item.contains('UPSC')
                                          ? 'Tests'
                                          : item.contains('Mathematics')
                                              ? 'Live Classes'
                                              : 'Courses');
                                    },
                                  ))
                              .toList(),
                        ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _openNotifications() {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _isDark ? const Color(0xff102b4b) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notifications', style: TextStyle(color: _primaryText, fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.notifications_active_outlined, color: _secondaryText), title: Text('Mathematics class starts at 5 PM', style: TextStyle(color: _primaryText))),
              ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.quiz_outlined, color: _secondaryText), title: Text('New General Studies quiz published', style: TextStyle(color: _primaryText))),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}
