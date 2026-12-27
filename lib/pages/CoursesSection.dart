import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class CoursesFooterSection extends StatelessWidget {
  const CoursesFooterSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Courses',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xff10152c)),
        ),
        const SizedBox(height: 20),
        const Text(
          'Browse the current course catalogue published by the academy.',
          style: TextStyle(fontSize: 14, height: 1.5, color: Color(0xff65718a)),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.courses),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('View all courses'),
        ),
      ],
    );
  }
}
