import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  final menuOpen = false.obs;
  final selectedNav = 'Home'.obs;

  void selectNav(String value) {
    selectedNav.value = value;
  }

  void syncSelectedNav(String route) {
    final normalized = route.split('?').first.toLowerCase();
    final String selected;
    if (normalized == '/profile' || normalized.startsWith('/profile/') ||
        normalized == '/profile-settings' || normalized == '/payment' ||
        normalized == '/checkout' || normalized == '/course-checkout') {
      selected = '';
    } else if (normalized.contains('live') || normalized.contains('lecture-room')) {
      selected = 'Live Classes';
    } else if (normalized == '/my-courses' || normalized.startsWith('/my-courses/')) {
      selected = 'My Courses';
    } else if (normalized == '/courses' || normalized.startsWith('/course')) {
      selected = 'Courses';
    } else if (normalized == '/tests' || normalized.startsWith('/tests/')) {
      selected = 'Tests';
    } else if (normalized == '/about' || normalized.startsWith('/about/')) {
      selected = 'About';
    } else {
      selected = 'Home';
    }
    if (selectedNav.value != selected) selectedNav.value = selected;
  }

  @override
  void onInit() {
    super.onInit();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    );

    slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    animationController.forward();
  }

  void toggleMenu() {
    menuOpen.toggle();
  }

  @override
  void onClose() {
    scrollController.dispose();
    animationController.dispose();
    super.onClose();
  }
}
