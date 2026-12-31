import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mehnatse_product/pages/widget/CourseHtmlDescription.dart';

Finder visibleText(String value) => find.byWidgetPredicate((widget) {
      if (widget is Text) {
        final content = widget.data ?? widget.textSpan?.toPlainText() ?? '';
        return content.contains(value);
      }
      if (widget is RichText) {
        return widget.text.toPlainText().contains(value);
      }
      return false;
    });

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

      expect(visibleText('Android App Course'), findsOneWidget);
      expect(visibleText('Android is open source.'), findsOneWidget);
      expect(visibleText('Layouts and widgets'), findsOneWidget);
      expect(visibleText('Navigation and state'), findsOneWidget);
      expect(visibleText('<p>'), findsNothing);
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
        visibleText('A complete course with lessons and practice.'),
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

      expect(visibleText('First paragraph.'), findsOneWidget);
      expect(visibleText('Second paragraph.'), findsOneWidget);
      expect(visibleText('Third paragraph at the end.'), findsOneWidget);
    });
  });
}
