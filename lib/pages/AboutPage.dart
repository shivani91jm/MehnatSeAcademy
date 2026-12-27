import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/home_controller.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/core/responsive.dart';
import 'package:mehnatse_product/pages/AboutSection.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';
import 'package:mehnatse_product/pages/widget/AcademyHeader.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';
import 'package:mehnatse_product/pages/widget/AnimatedGlassCard.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().selectedNav.value = 'About';
    }
    final width = MediaQuery.of(context).size.width;
    final horizontal = width < Responsive.mobileBreakpoint
        ? 16.0
        : width < Responsive.tabletBreakpoint
        ? 28.0
        : 54.0;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBlueBackground()),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontal),
                    child: Column(
                      children: [
                        const SizedBox(height: 14),
                        const AcademyHeader(),
                        const SizedBox(height: 28),
                        const AnimatedGlassCard(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 42,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'About Mehnat Se Academy',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Empowering students with structured learning and expert mentorship.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        AnimatedGlassCard(
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(minHeight: 280),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.surfaceTint,
                                  AppColors.surfaceTintEnd,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: AppColors.borderBlue),
                            ),
                            padding: const EdgeInsets.all(24),
                            child: const AboutSection(),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                  const WebsiteFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
