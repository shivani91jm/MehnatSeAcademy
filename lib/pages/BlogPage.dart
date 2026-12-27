import 'package:flutter/material.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/core/DesktopNavbar.dart';
import 'package:mehnatse_product/core/TopBar.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';

class BlogPage extends StatelessWidget {
  const BlogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const TopBar(),
          const ResponsiveNavbar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
                    color: const Color(0xFFF5F5FB),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Latest Blog & Articles",
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Stay updated with exam tips and preparation strategies.",
                              style: TextStyle(fontSize: 16, color: AppColors.muted),
                            ),
                            const SizedBox(height: 40),
                            ...List.generate(3, (index) => Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Exam Strategy • December 27, 2026",
                                    style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    index == 0
                                        ? "How to Master Mathematics Concepts for Board Exams"
                                        : index == 1
                                        ? "Top 5 Time Management Tips During Exam Preparation"
                                        : "Why Consistent Practice is Key to Scoring 95%+",
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.dark),
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "Read expert advice on how to approach complex topics, manage your study schedule effectively, and score high.",
                                    style: TextStyle(fontSize: 14, color: AppColors.muted, height: 1.5),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),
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
