import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/AboutSection.dart';
import 'package:mehnatse_product/pages/BottomBar.dart';
import 'package:mehnatse_product/pages/ContactSection.dart';
import 'package:mehnatse_product/pages/CoursesSection.dart';
import 'package:mehnatse_product/core/url_launcher_helper.dart';

class WebsiteFooter extends StatelessWidget {
  const WebsiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Main Footer
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width > 1000 ? 80 : 30,
              vertical: 70,
            ),
            child: width > 800
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: AboutSection()),
                      const Expanded(child: CoursesFooterSection()),

                      Expanded(child: ContactSection()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AboutSection(),
                      const SizedBox(height: 40),
                      CoursesFooterSection(),
                      const SizedBox(height: 40),
                      ContactSection(),
                    ],
                  ),
          ),

          const Padding(
            padding: EdgeInsets.only(bottom: 24),
            child: _SocialLinks(),
          ),

          // Bottom Bar
          const BottomBar(),
        ],
      ),
    );
  }
}

class _SocialLinks extends StatelessWidget {
  const _SocialLinks();

  static final Uri instagramUrl = Uri.parse(
    'https://www.instagram.com/mehnatse36/',
  );
  static final Uri facebookUrl = Uri.parse(
    'https://www.facebook.com/profile.php?id=61591003143933',
  );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      children: [
        OutlinedButton.icon(
          onPressed: () => openExternalUrl(instagramUrl),
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Instagram'),
        ),
        OutlinedButton.icon(
          onPressed: () => openExternalUrl(facebookUrl),
          icon: const Icon(Icons.facebook_rounded),
          label: const Text('Facebook'),
        ),
      ],
    );
  }
}
