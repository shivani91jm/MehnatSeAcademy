import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mehnatse_product/routes/app_routes.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';

class AcademyHeader extends GetView<HomeController> {
  const AcademyHeader({super.key});

  static const navy = Color(0xff092b70);
  static const blue = Color(0xff0875ee);

  @override
  Widget build(BuildContext context) {
    controller.syncSelectedNav(Get.currentRoute);
    final profileName = ''.obs;
    const storage = FlutterSecureStorage();
    storage.read(key: 'user_name').then((value) {
      profileName.value = value?.trim() ?? '';
    });
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final isMobile = width < 650;
        final isTablet = width >= 650 && width < 1050;

        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: isMobile ? 70 : 76,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile
                    ? 12
                    : isTablet
                    ? 16
                    : 22,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.78),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withOpacity(0.9),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // ACADEMY LOGO
                  SizedBox(
                    width: 55,
                    height: 55,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.jpeg',
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) {
                          return const CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.school, size: 30, color: navy),
                          );
                        },
                      ),
                    ),
                  ),

                  Column(
                    children: [
                      const SizedBox(height: 15),
                      const Text(
                        'MEHNAT SE ACADEMY',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),

                      const Text(
                        'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: blue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // DESKTOP NAVIGATION
                  if (!isMobile) ...[_navigation(isTablet), const Spacer()],

                  // SEARCH
                  _actionButton(
                    icon: Icons.search_rounded,
                    onTap: () {
                      _openSearch();
                    },
                  ),

                  const SizedBox(width: 7),

                  // NOTIFICATION
                  _notificationButton(),

                  const SizedBox(width: 9),

                  // STUDENT PROFILE
                  if (!isMobile) _profile(isTablet, profileName),

                  // MOBILE MENU
                  if (isMobile)
                    IconButton(
                      onPressed: () => _openMobileMenu(),
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: navy,
                        size: 28,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navigation(bool isTablet) {
    final items = isTablet
        ? ['Home', 'Courses', 'Tests']
        : ['Home', 'Courses', 'Live Classes', 'Tests', 'About'];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xffedf6ff).withOpacity(.9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((item) {
          return Obx(() {
            final selected = controller.selectedNav.value == item;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: selected ? blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: blue.withOpacity(.22),
                            blurRadius: 10,
                          ),
                        ]
                      : [],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(25),
                  onTap: () {
                    controller.selectNav(item);
                    switch (item) {
                      case 'Home':
                        Get.toNamed(AppRoutes.home);
                      case 'Courses':
                        Get.toNamed(AppRoutes.courses);
                      case 'Live Classes':
                        Get.toNamed(AppRoutes.liveLobby);
                      case 'Tests':
                        Get.toNamed(AppRoutes.tests);
                      case 'About':
                        Get.toNamed(AppRoutes.about);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 11 : 15,
                      vertical: 11,
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        color: selected ? Colors.white : navy,
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 11 : 12,
                      ),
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

  Widget _actionButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.85),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xffdcecff)),
          ),
          child: Icon(icon, color: navy, size: 21),
        ),
      ),
    );
  }

  Widget _notificationButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _actionButton(
          icon: Icons.notifications_none_rounded,
          onTap: () {
            _openNotifications();
          },
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            height: 16,
            width: 16,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
            child: const Text(
              '2',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _profile(bool isTablet, RxString profileName) {
    return FutureBuilder<bool>(
      future: AuthRepository().isLoggedIn(),
      builder: (context, snapshot) {
        final loggedIn = snapshot.data == true;

        // Guests get two clear actions immediately; do not leave an empty
        // avatar/grey placeholder while secure storage is loading.
        if (!loggedIn) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: () => Get.toNamed(AppRoutes.login),
                style: OutlinedButton.styleFrom(
                  foregroundColor: navy,
                  side: const BorderSide(color: Color(0xffb9d8fb)),
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 9 : 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  'Login',
                  style: TextStyle(
                    fontSize: isTablet ? 11 : 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              ElevatedButton(
                onPressed: () => Get.toNamed(AppRoutes.register),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 9 : 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  'Register',
                  style: TextStyle(
                    fontSize: isTablet ? 11 : 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          );
        }

        return PopupMenuButton<String>(
          tooltip: 'Student Profile',
          onSelected: (value) async {
            switch (value) {
              case 'profile':
                Get.toNamed(AppRoutes.profile);
                break;
              case 'settings':
                Get.toNamed(AppRoutes.profileSettings);
                break;
              case 'courses':
                Get.toNamed(AppRoutes.courses);
                break;
              case 'studio':
                Get.toNamed(AppRoutes.liveLobby);
                break;
              case 'logout':
                await AuthRepository().clearSession();
                Get.offAllNamed(AppRoutes.home);
                break;
            }
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'profile', child: Text('My Profile')),
            PopupMenuItem(value: 'settings', child: Text('Profile Settings')),
            PopupMenuItem(value: 'courses', child: Text('My Courses')),
            PopupMenuItem(value: 'studio', child: Text('Live Classes')),
            PopupMenuItem(value: 'logout', child: Text('Logout')),
          ],
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 7 : 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.85),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xffdcecff)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(0xffd7eaff),
                  child: Icon(Icons.person, color: navy, size: 19),
                ),
                if (!isTablet) ...[
                  const SizedBox(width: 7),
                  Obx(
                    () => Text(
                      profileName.value.isEmpty
                          ? 'Profile'
                          : profileName.value,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 17,
                    color: navy,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMobileMenu() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 45,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            FutureBuilder<bool>(
              future: AuthRepository().isLoggedIn(),
              builder: (context, snapshot) {
                final loggedIn = snapshot.data == true;
                return Column(children: [
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined, color: blue),
                    title: Text(loggedIn ? 'My Profile' : 'Login'),
                    onTap: () { Get.back(); Get.toNamed(loggedIn ? AppRoutes.profile : AppRoutes.login); },
                  ),
                  ListTile(
                    leading: Icon(loggedIn ? Icons.settings_outlined : Icons.person_add_alt_1, color: blue),
                    title: Text(loggedIn ? 'Profile Settings' : 'Register'),
                    onTap: () { Get.back(); Get.toNamed(loggedIn ? AppRoutes.profileSettings : AppRoutes.register); },
                  ),
                  if (loggedIn) ListTile(
                    leading: const Icon(Icons.logout, color: Colors.redAccent),
                    title: const Text('Logout'),
                    onTap: () async { await AuthRepository().clearSession(); Get.back(); Get.offAllNamed(AppRoutes.home); },
                  ),
                  const Divider(),
                ]);
              },
            ),
            for (final item in [
              'Home',
              'Courses',
              'Live Classes',
              'Tests',
              'About',
              'Contact',
            ])
              Obx(
                () => ListTile(
                  leading: const Icon(Icons.school_outlined, color: blue),
                  title: Text(
                    item,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: controller.selectedNav.value == item
                      ? const Icon(Icons.check_circle, color: blue)
                      : null,
                  onTap: () {
                    controller.selectNav(item);
                    Get.back();
                    switch (item) {
                      case 'Home':
                        Get.toNamed(AppRoutes.home);
                      case 'Courses':
                        Get.toNamed(AppRoutes.courses);
                      case 'Live Classes':
                        Get.toNamed(AppRoutes.liveLobby);
                      case 'Tests':
                        Get.toNamed(AppRoutes.tests);
                      case 'About':
                        Get.toNamed(AppRoutes.about);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
      isScrollControlled: true,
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
              const SizedBox(height: 16),
              Obx(() {
                final q = query.value.trim().toLowerCase();
                final data = <String>[
                  'Android App Development',
                  'UPSC General Studies',
                  'Mathematics Revision',
                  'Quantitative Aptitude Quiz',
                ];
                final matches = q.isEmpty
                    ? data
                    : data
                          .where((item) => item.toLowerCase().contains(q))
                          .toList();
                return SizedBox(
                  height: 180,
                  child: matches.isEmpty
                      ? const Center(child: Text('No matches'))
                      : ListView(
                          children: [
                            for (final item in matches)
                              ListTile(
                                title: Text(item),
                                onTap: () {
                                  Get.back();
                                  if (item.contains('Quiz') ||
                                      item.contains('UPSC General')) {
                                    Get.toNamed(AppRoutes.tests);
                                  } else if (item.contains('Mathematics')) {
                                    Get.toNamed(AppRoutes.liveLobby);
                                  } else {
                                    Get.toNamed(AppRoutes.courses);
                                  }
                                },
                              ),
                          ],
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
    final read = <int>{}.obs;
    Get.bottomSheet(
      Obx(
        () => Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < 2; i++)
                ListTile(
                  leading: Icon(
                    read.contains(i)
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: blue,
                  ),
                  title: Text(
                    i == 0
                        ? 'Mathematics class starts at 5 PM'
                        : 'New General Studies quiz published',
                  ),
                  trailing: TextButton(
                    onPressed: () => read.add(i),
                    child: Text(read.contains(i) ? 'Read' : 'Mark read'),
                  ),
                ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
