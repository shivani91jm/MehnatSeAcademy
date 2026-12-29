import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';
import 'package:mehnatse_product/pages/widget/AcademyHeader.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';

/// Shared public-page layout. The HomeView is the visual reference:
/// home_bg, AcademyHeader, soft blue glass surfaces and the same footer.
class AcademyPageShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget content;
  final String? motivationalQuote;
  final bool glassContent;
  final bool showHero;

  const AcademyPageShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.content,
    this.motivationalQuote,
    this.glassContent = true,
    this.showHero = true,
  });

  static const Color navy = Color(0xff092b70);
  static const Color blue = Color(0xff086fe8);
  static const Color slate = Color(0xff496481);
  static const Color borderBlue = Color(0xffc5e3ff);
  static const Color surfaceTint = Color(0xfff4f9ff);
  static const Color surfaceTintEnd = Color(0xffe7f2ff);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: isDark
                ? const AnimatedBlueBackground()
                : Image.asset(
                    'assets/images/home_bg.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [surfaceTint, surfaceTintEnd],
                        ),
                      ),
                    ),
                  ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    (isDark ? const Color(0xff06152d) : Colors.white).withOpacity(isDark ? .08 : .10),
                    (isDark ? const Color(0xff06152d) : surfaceTint).withOpacity(isDark ? .22 : .34),
                    (isDark ? const Color(0xff06152d) : surfaceTintEnd).withOpacity(isDark ? .32 : .52),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final mobile = width < 650;
                final tablet = width >= 650 && width < 1050;
                final horizontal = mobile ? 16.0 : tablet ? 24.0 : 48.0;

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 0),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1280),
                            child: const AcademyHeader(),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 0),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1280),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (showHero) ...[
                                  _PageHero(
                                    title: title,
                                    subtitle: subtitle,
                                    quote: motivationalQuote,
                                    compact: mobile,
                                    isDark: isDark,
                                  ),
                                  SizedBox(height: mobile ? 20 : 28),
                                ],
                                if (glassContent)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(28),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                                      child: Container(
                                        width: double.infinity,
                                        constraints: const BoxConstraints(minHeight: 280),
                                        padding: EdgeInsets.all(mobile ? 14 : 26),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              (isDark ? const Color(0xff102b4b) : Colors.white).withOpacity(.88),
                                              (isDark ? const Color(0xff071a35) : surfaceTint).withOpacity(.82),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(28),
                                          border: Border.all(
                                            color: (isDark ? const Color(0xff5e91c8) : Colors.white).withOpacity(.55),
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: blue.withOpacity(.10),
                                              blurRadius: 28,
                                              offset: const Offset(0, 12),
                                            ),
                                          ],
                                        ),
                                        child: content,
                                      ),
                                    ),
                                  )
                                else
                                  content,
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 42),
                      const WebsiteFooter(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PageHero extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? quote;
  final bool compact;
  final bool isDark;

  const _PageHero({
    required this.title,
    required this.subtitle,
    required this.quote,
    required this.compact,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 20 : 36,
            vertical: compact ? 26 : 36,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (isDark ? const Color(0xff102b4b) : Colors.white).withOpacity(.90),
                (isDark ? const Color(0xff071a35) : const Color(0xffe7f2ff)).withOpacity(.84),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: (isDark ? const Color(0xff5e91c8) : Colors.white).withOpacity(.65), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff086fe8).withOpacity(.12),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xff086fe8).withOpacity(.09),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: isDark ? const Color(0xff5e91c8) : const Color(0xffc5e3ff)),
                ),
                child: const Text(
                  'MEHNAT SE ACADEMY',
                  style: TextStyle(
                    color: isDark ? const Color(0xffb9c5ff) : const Color(0xff086fe8),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? const Color(0xfff4f7ff) : const Color(0xff092b70),
                  fontSize: compact ? 27 : 38,
                  height: 1.12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? const Color(0xffcad8ee) : const Color(0xff496481),
                    fontSize: compact ? 13 : 15,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (quote != null && quote!.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: (isDark ? const Color(0xff1a3556) : Colors.white).withOpacity(.70),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? const Color(0xff5e91c8) : const Color(0xffc5e3ff)),
                  ),
                  child: Text(
                    quote!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: isDark ? const Color(0xfff4f7ff) : const Color(0xff092b70),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
