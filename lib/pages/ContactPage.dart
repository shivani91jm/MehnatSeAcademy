import 'package:flutter/material.dart';
import 'package:mehnatse_product/core/AppColors.dart';
import 'package:mehnatse_product/core/DesktopNavbar.dart';
import 'package:mehnatse_product/core/TopBar.dart';
import 'package:mehnatse_product/pages/ContactSection.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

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
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Contact Us",
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              "Get in touch with us for inquiries, admissions, or support.",
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.muted,
                              ),
                            ),
                            SizedBox(height: 40),
                            ContactSection(),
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
