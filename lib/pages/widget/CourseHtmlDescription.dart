import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

/// Renders Admin-authored course HTML with the same typography on every
/// course surface. The source HTML is preserved; tags are never shown as text.
class CourseHtmlDescription extends StatelessWidget {
  final String html;
  final Color textColor;
  final double fontSize;
  final double lineHeight;
  final double? maxHeight;

  const CourseHtmlDescription({
    super.key,
    required this.html,
    required this.textColor,
    this.fontSize = 14,
    this.lineHeight = 1.65,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final content = Html(
      data: html,
      style: {
        'body': Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          color: textColor,
          fontSize: FontSize(fontSize),
          lineHeight: LineHeight(lineHeight),
        ),
        'p': Style(
          margin: Margins.only(bottom: 9),
          lineHeight: LineHeight(lineHeight),
        ),
        'h1': Style(
          color: textColor,
          fontSize: FontSize(fontSize * 1.55),
          fontWeight: FontWeight.w900,
          margin: Margins.only(top: 8, bottom: 8),
        ),
        'h2': Style(
          color: textColor,
          fontSize: FontSize(fontSize * 1.35),
          fontWeight: FontWeight.w800,
          margin: Margins.only(top: 8, bottom: 7),
        ),
        'h3': Style(
          color: textColor,
          fontSize: FontSize(fontSize * 1.15),
          fontWeight: FontWeight.w800,
          margin: Margins.only(top: 7, bottom: 6),
        ),
        'strong': Style(fontWeight: FontWeight.w800),
        'b': Style(fontWeight: FontWeight.w800),
        'ul': Style(
          margin: Margins.only(left: 4, bottom: 8),
          padding: HtmlPaddings.only(left: 14),
        ),
        'ol': Style(
          margin: Margins.only(left: 4, bottom: 8),
          padding: HtmlPaddings.only(left: 14),
        ),
        'li': Style(
          margin: Margins.only(bottom: 4),
          lineHeight: LineHeight(lineHeight),
        ),
        'blockquote': Style(
          margin: Margins.only(left: 8, top: 8, bottom: 8),
          padding: HtmlPaddings.only(left: 10),
          border: Border(
            left: BorderSide(color: textColor.withOpacity(.35), width: 3),
          ),
        ),
        'img': Style(
          width: Width(100, Unit.percent),
          height: Height.auto(),
        ),
      },
    );

    if (maxHeight == null) {
      return SizedBox(width: double.infinity, child: content);
    }

    return SizedBox(
      width: double.infinity,
      height: maxHeight,
      child: ClipRect(child: content),
    );
  }
}
