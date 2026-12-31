import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mehnatse_product/pages/widget/CourseHtmlDescription.dart';

void main() {
  group('CourseHtmlDescription', () {
    testWidgets('renders formatted Admin HTML as visible text', (tester) async {
      const html = '''
        <h2>Android App Course</h2>
        <p><strong>Android is open source.</strong> Learn app development step by step.</p>
        <ul>
          <li>Layouts and widgets</li>
          <li>Navigation and state</li>
        </ul>
      ''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CourseHtmlDescription(
                  html: html,
                  textColor: Colors.black,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Android App Course'), findsOneWidget);
      expect(find.textContaining('Android is open source.'), findsOneWidget);
      expect(find.text('Layouts and widgets'), findsOneWidget);
      expect(find.text('Navigation and state'), findsOneWidget);
      expect(find.textContaining('<p>'), findsNothing);
    });

    testWidgets('renders plain text descriptions without requiring HTML tags',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CourseHtmlDescription(
              html: 'A complete course with lessons and practice.',
              textColor: Colors.black,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('A complete course with lessons and practice.'),
        findsOneWidget,
      );
    });

    testWidgets('does not clip the full description when no maxHeight is set',
        (tester) async {
      const html = '<p>First paragraph.</p><p>Second paragraph.</p>'
          '<p>Third paragraph at the end.</p>';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CourseHtmlDescription(
                html: html,
                textColor: Colors.black,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('First paragraph.'), findsOneWidget);
      expect(find.textContaining('Second paragraph.'), findsOneWidget);
      expect(find.textContaining('Third paragraph at the end.'), findsOneWidget);
    });
  });
}
