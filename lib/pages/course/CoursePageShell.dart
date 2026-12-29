import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/widget/AcademyPageShell.dart';

/// Kept as a compatibility wrapper so existing course/live/test routes keep
/// their current API while sharing the HomeView public-page design.
class CoursePageShell extends StatelessWidget {
  final String title;
  final Widget content;
  final bool glassContent;
  final bool showHero;

  const CoursePageShell({
    super.key,
    required this.title,
    required this.content,
    this.glassContent = true,
    this.showHero = true,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (title) {
      'Courses' => 'Explore structured learning paths designed to help you learn, practice and achieve.',
      'Live Classes' => 'Join expert-led sessions and learn with your academy in real time.',
      'Mock Tests & Practice' || 'Mock Tests & Practice Quizzes' => 'Practice regularly, build confidence and track your preparation.',
      _ => 'Learn, practice and move closer to your goals with Mehnat Se Academy.',
    };

    return AcademyPageShell(
      title: title,
      subtitle: subtitle,
      content: content,
      glassContent: glassContent,
      showHero: showHero,
    );
  }
}
