import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/userpurchase_dashborad/MyCoursesView.dart';

/// Backwards-compatible entry point for older navigation call sites.
/// The verified GetX MyCoursesView is the single source of truth.
class MyCoursesPage extends StatelessWidget {
  const MyCoursesPage({super.key});

  @override
  Widget build(BuildContext context) => const MyCoursesView();
}
