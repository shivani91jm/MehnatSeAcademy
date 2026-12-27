import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/course/CourseListScreen.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';

class Courselistpage extends StatefulWidget {
  const Courselistpage({super.key});

  @override
  State<Courselistpage> createState() => _CourselistpageState();
}

class _CourselistpageState extends State<Courselistpage> {
  @override
  Widget build(BuildContext context) {
    return const CoursePageShell(title: 'Courses', content: CoursePage());
  }
}
