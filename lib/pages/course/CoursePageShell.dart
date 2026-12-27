import 'package:flutter/material.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/core/responsive.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';
import 'package:mehnatse_product/pages/widget/AcademyHeader.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';
import 'package:mehnatse_product/pages/widget/AnimatedGlassCard.dart';

class CoursePageShell extends StatelessWidget {
  final String title;
  final Widget content;

  const CoursePageShell({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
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
                        AnimatedGlassCard(
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontal,
                              vertical: width < Responsive.mobileBreakpoint
                                  ? 28
                                  : 42,
                            ),
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        AnimatedGlassCard(
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 280),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.surfaceTint,
                                  AppColors.surfaceTintEnd,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: content,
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
