import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';
import 'package:mehnatse_product/pages/widget/AcademyHeader.dart';

class AcademyPageShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget content;
  final String? motivationalQuote;

  const AcademyPageShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.content,
    this.motivationalQuote,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final mobile = width < 650;
    final pad = mobile ? 16.0 : 54.0;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/home_bg.png', fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AcademyHeader(),
                        const SizedBox(height: 28),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: EdgeInsets.all(mobile ? 20 : 32),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xfff4f9ff).withOpacity(0.88),
                                    const Color(0xffe7f2ff).withOpacity(0.78),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: mobile ? 28 : 38,
                                      fontWeight: FontWeight.w900,
                                      color: const Color(0xff092b70),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    subtitle,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Color(0xff496481),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (motivationalQuote != null) ...[
                                    const SizedBox(height: 18),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xff086fe8).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        motivationalQuote!,
                                        style: const TextStyle(
                                          color: Color(0xff092b70),
                                          fontSize: 13,
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: EdgeInsets.all(mobile ? 16 : 28),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: content,
                            ),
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
