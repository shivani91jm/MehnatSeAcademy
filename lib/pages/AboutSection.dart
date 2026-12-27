import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/core/widget/app_logo.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class AboutSection extends StatelessWidget {
  const AboutSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppLogo(width: 250),
        const SizedBox(
          width: 300,
          child: Text(
            'We understand that every student has unique needs and abilities. Our learning experience is designed to help students build skills through structured study and practice.',
            style: TextStyle(fontSize: 15, height: 1.7, color: Color(0xff65718a)),
          ),
        ),
        const SizedBox(height: 28),
        ElevatedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.courses),
          icon: const Icon(Icons.arrow_forward, size: 20),
          label: const Text('Explore Courses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff086fe8),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            elevation: 0,
          ),
        ),
      ],
    );
  }
}
