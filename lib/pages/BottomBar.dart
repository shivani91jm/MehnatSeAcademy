import 'package:flutter/material.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: dark ? const Color(0xff06152d) : const Color(0xffe5f0fc),
        border: Border(
          top: BorderSide(
            color: dark ? const Color(0xff35577d) : const Color(0xffc5dff8),
          ),
        ),
      ),
      child: Text(
        'Made with ❤️ for Students',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: dark ? const Color(0xffcad8ee) : const Color(0xff24436b),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
