import 'package:flutter/material.dart';

class BottomBar extends StatelessWidget {
  const BottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 650;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 18 : 54,
        vertical: 17,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xffe7f2ff), Color(0xffd9ebff), Color(0xffe7f2ff)],
        ),
        border: Border(top: BorderSide(color: Color(0xffc5e3ff))),
      ),
      child: mobile
          ? const Column(
              children: [
                Text(
                  '© 2026 MehnatSe Academy. All rights reserved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xff496481),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Made with ❤️ for Students',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xff092b70),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '© 2026 MehnatSe Academy. All rights reserved.',
                  style: TextStyle(
                    color: Color(0xff496481),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Made with ❤️ for Students',
                  style: TextStyle(
                    color: Color(0xff092b70),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}
