import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/BottomBar.dart';
import 'package:mehnatse_product/pages/ContactSection.dart';
import 'package:mehnatse_product/pages/CoursesSection.dart';
import 'package:mehnatse_product/core/url_launcher_helper.dart';
import 'package:mehnatse_product/core/widget/app_logo.dart';

class WebsiteFooter extends StatelessWidget {
  const WebsiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < 650;
    final horizontal = width < 650 ? 16.0 : width < 1050 ? 24.0 : 48.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark ? const [Color(0xff071a35), Color(0xff102b4b)] : const [Color(0xfff4f9ff), Color(0xffe7f2ff)],
        ),
        border: Border(top: BorderSide(color: dark ? const Color(0x665e91c8) : const Color(0xffc5e3ff), width: 1.2)),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(horizontal, mobile ? 38 : 54, horizontal, 34),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: mobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FooterBrand(),
                          const SizedBox(height: 34),
                          const CoursesFooterSection(),
                          const SizedBox(height: 34),
                          const ContactSection(),
                        ],
                      )
                    : const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 4, child: _FooterBrand()),
                          SizedBox(width: 32),
                          Expanded(flex: 3, child: CoursesFooterSection()),
                          SizedBox(width: 32),
                          Expanded(flex: 3, child: ContactSection()),
                        ],
                      ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 24),
            child: _SocialLinks(),
          ),
          const BottomBar(),
        ],
      ),
    );
  }
}

class _SocialLinks extends StatelessWidget {
  const _SocialLinks();

  static final Uri instagramUrl = Uri.parse('https://www.instagram.com/mehnatse36/');
  static final Uri facebookUrl = Uri.parse('https://www.facebook.com/profile.php?id=61591003143933');

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        OutlinedButton.icon(
          onPressed: () => openExternalUrl(instagramUrl),
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Instagram'),
          style: OutlinedButton.styleFrom(
            foregroundColor: dark ? const Color(0xfff4f7ff) : const Color(0xff092b70),
            side: BorderSide(color: dark ? const Color(0x665e91c8) : const Color(0xffc5e3ff)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => openExternalUrl(facebookUrl),
          icon: const Icon(Icons.facebook_rounded),
          label: const Text('Facebook'),
          style: OutlinedButton.styleFrom(
            foregroundColor: dark ? const Color(0xfff4f7ff) : const Color(0xff092b70),
            side: BorderSide(color: dark ? const Color(0x665e91c8) : const Color(0xffc5e3ff)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }
}


class _FooterBrand extends StatelessWidget {
  const _FooterBrand();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppLogo(width: 150),
        const SizedBox(height: 12),
        Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          style: TextStyle(
            color: dark ? const Color(0xffcad8ee) : const Color(0xff496481),
            fontSize: 13,
            height: 1.55,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Learn • Practice • Achieve',
          style: TextStyle(
            color: dark ? const Color(0xffb9c5ff) : const Color(0xff3155d9),
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: .4,
          ),
        ),
      ],
    );
  }
}
