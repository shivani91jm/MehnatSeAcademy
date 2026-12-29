import 'package:flutter/material.dart';
import 'package:mehnatse_product/core/url_launcher_helper.dart';
import 'package:mehnatse_product/core/widget/app_logo.dart';
import 'package:mehnatse_product/pages/BottomBar.dart';

/// Intentionally compact site footer. Academy information belongs on AboutPage.
class WebsiteFooter extends StatelessWidget {
  const WebsiteFooter({super.key});

  static final Uri instagramUrl =
      Uri.parse('https://www.instagram.com/mehnatse36/');
  static final Uri facebookUrl =
      Uri.parse('https://www.facebook.com/profile.php?id=61591003143933');

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mobile = MediaQuery.sizeOf(context).width < 650;
    final foreground = dark ? const Color(0xffeaf2ff) : const Color(0xff24436b);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: dark ? const Color(0xff071a35) : const Color(0xffedf5ff),
        border: Border(
          top: BorderSide(
            color: dark ? const Color(0xff35577d) : const Color(0xffc5dff8),
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 16 : 40,
        vertical: mobile ? 16 : 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: mobile
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLogo(width: 118),
                        const SizedBox(height: 8),
                        Text(
                          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _FooterSocialLinks(
                          foreground: foreground,
                          instagramUrl: instagramUrl,
                          facebookUrl: facebookUrl,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const AppLogo(width: 118),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Text(
                            'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
                            style: TextStyle(
                              color: foreground,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _FooterSocialLinks(
                          foreground: foreground,
                          instagramUrl: instagramUrl,
                          facebookUrl: facebookUrl,
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '© 2026 MehnatSe Academy. All rights reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark ? const Color(0xffb8c9df) : const Color(0xff526783),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterSocialLinks extends StatelessWidget {
  final Color foreground;
  final Uri instagramUrl;
  final Uri facebookUrl;

  const _FooterSocialLinks({
    required this.foreground,
    required this.instagramUrl,
    required this.facebookUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      children: [
        IconButton(
          tooltip: 'Instagram',
          visualDensity: VisualDensity.compact,
          onPressed: () => openExternalUrl(instagramUrl),
          icon: Icon(Icons.camera_alt_outlined, color: foreground, size: 20),
        ),
        IconButton(
          tooltip: 'Facebook',
          visualDensity: VisualDensity.compact,
          onPressed: () => openExternalUrl(facebookUrl),
          icon: Icon(Icons.facebook_rounded, color: foreground, size: 20),
        ),
      ],
    );
  }
}
