import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/pages/AboutSection.dart';
import 'package:mehnatse_product/pages/widget/AcademyPageShell.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().selectedNav.value = 'About';
    }

    return const AcademyPageShell(
      title: 'About Mehnat Se Academy',
      subtitle: 'Empowering students with structured learning, expert mentorship and the confidence to achieve their goals.',
      motivationalQuote: 'परिश्रम और लगन से सफलता की ओर',
      content: AboutSection(),
    );
  }
}
