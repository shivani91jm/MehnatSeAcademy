import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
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
    await _authRepository.clearSession();
    isLoggedIn.value = false;
    profileName.value = '';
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

  late final HomeController controller;
  late final HeaderAuthController authController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
    authController = Get.isRegistered<HeaderAuthController>()
        ? Get.find<HeaderAuthController>()
        : Get.put(HeaderAuthController());

    // Re-read the session whenever the header is created. This also covers
    // login flows that replace the navigation stack instead of popping back.
    authController.refreshSession();
  }

  @override
  Widget build(BuildContext context) {
    controller.syncSelectedNav(Get.currentRoute);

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
              width: double.infinity,
              height: isMobile ? 70 : 76,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12 : isTablet ? 16 : 22,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.82),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withOpacity(.9),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(.10),
                    blurRadius: 20,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  _brand(isMobile, isTablet),

                  // Keep flexible space before the navigation/actions only.
                  const Spacer(),

                  if (!isMobile) ...[
                    _navigation(isTablet),
                    const SizedBox(width: 14),
                  ],

                  _actionButton(
                    icon: Icons.search_rounded,
                    onTap: _openSearch,
                  ),

                  if (!isMobile) ...[
                    const SizedBox(width: 8),
                    _notificationButton(),
                    const SizedBox(width: 10),
                    _profileArea(isTablet),
                  ],

                  if (isMobile)
                    IconButton(
                      tooltip: 'Open menu',
                      onPressed: _openMobileMenu,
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

  Widget _brand(bool isMobile, bool isTablet) {
    final logoSize = isMobile ? 42.0 : 48.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset(
            'assets/images/logo.jpeg',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => CircleAvatar(
              radius: logoSize / 2,
              backgroundColor: const Color(0xffeaf3ff),
              child: const Icon(Icons.school_rounded, color: navy),
            ),
          ),
        ),
        const SizedBox(width: 9),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isMobile ? 112 : isTablet ? 150 : 225,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isMobile ? 'MEHNAT SE' : 'MEHNAT SE ACADEMY',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: navy,
                  fontSize: isMobile ? 12 : isTablet ? 12 : 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: isMobile ? .5 : 1.2,
                ),
              ),
              if (!isMobile)
                const Text(
                  'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: blue,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _navigation(bool isTablet) {
    final items = isTablet
        ? ['Home', 'Courses', 'Tests']
        : ['Home', 'Courses', 'Live Classes', 'Tests', 'About'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xffedf6ff),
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
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: selected ? blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: blue.withOpacity(.20),
                            blurRadius: 9,
                          ),
                        ]
                      : null,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(25),
                  onTap: () => _navigate(item),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 10 : 13,
                      vertical: 11,
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        color: selected ? Colors.white : navy,
                        fontWeight: FontWeight.w700,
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

  Widget _actionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.9),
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
          onTap: _openNotifications,
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            height: 9,
            width: 9,
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileArea(bool isTablet) {
    return Obx(() {
      if (!authController.isLoggedIn.value) {
        return ElevatedButton(
          onPressed: () {
            Get.toNamed(AppRoutes.login)?.then((_) {
              authController.refreshSession();
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 10 : 15,
              vertical: 12,
            ),
            shape: const StadiumBorder(),
          ),
          child: const Text(
            'Login / Sign Up',
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      }

      final name = authController.profileName.value.trim();
      return PopupMenuButton<String>(
        tooltip: 'Student profile',
        padding: EdgeInsets.zero,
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
            case 'live':
              Get.toNamed(AppRoutes.liveLobby);
              break;
            case 'logout':
              await authController.logout();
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
          PopupMenuItem(value: 'live', child: Text('Live Classes')),
          PopupMenuItem(value: 'logout', child: Text('Logout')),
        ],
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xffdcecff),
              child: Icon(Icons.person, color: navy, size: 19),
            ),
            if (!isTablet) ...[
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(
                  'Welcome, ${name.isEmpty ? 'Student' : name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: navy,
              ),
            ],
          ],
        ),
      );
    });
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

  void _openMobileMenu() {
    Get.bottomSheet(
      SafeArea(
        child: Container(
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
              Obx(() {
                if (authController.isLoggedIn.value) {
                  return Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.account_circle_outlined,
                          color: blue,
                        ),
                        title: const Text('My Profile'),
                        onTap: () {
                          Get.back();
                          Get.toNamed(AppRoutes.profile);
                        },
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.settings_outlined,
                          color: blue,
                        ),
                        title: const Text('Profile Settings'),
                        onTap: () {
                          Get.back();
                          Get.toNamed(AppRoutes.profileSettings);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text('Logout'),
                        onTap: () {
                          Get.back();
                          authController.logout();
                        },
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.login_rounded, color: blue),
                      title: const Text('Login'),
                      onTap: () {
                        Get.back();
                        Get.toNamed(AppRoutes.login)?.then((_) {
                          authController.refreshSession();
                        });
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.person_add_alt_1,
                        color: blue,
                      ),
                      title: const Text('Sign Up'),
                      onTap: () {
                        Get.back();
                        Get.toNamed(AppRoutes.register)?.then((_) {
                          authController.refreshSession();
                        });
                      },
                    ),
                  ],
                );
              }),
              const Divider(),
              for (final item in [
                'Home',
                'Courses',
                'Live Classes',
                'Tests',
                'About',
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
                      Get.back();
                      _navigate(item);
                    },
                  ),
                ),
            ],
          ),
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
