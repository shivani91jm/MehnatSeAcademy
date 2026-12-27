import 'package:flutter/material.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';

class TestsPage extends StatelessWidget {
  const TestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Mock Tests & Practice',
      glassContent: false,
      showHero: false,
      content: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.88),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xffc5e3ff)),
              boxShadow: [
                BoxShadow(color: const Color(0xff086fe8).withOpacity(.08), blurRadius: 24, offset: const Offset(0, 10)),
              ],
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fact_check_outlined, size: 58, color: Color(0xff086fe8)),
                SizedBox(height: 18),
                Text(
                  'No tests are available right now',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xff092b70), fontSize: 23, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 9),
                Text(
                  'Published tests will appear here when they are available from the academy. No sample questions or simulated test results are shown.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xff496481), fontSize: 14, height: 1.55),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
