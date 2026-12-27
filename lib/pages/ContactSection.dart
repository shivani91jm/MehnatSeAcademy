import 'package:flutter/material.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Color(0xff10152c),
          ),
        ),
        const SizedBox(height: 20),
        const Icon(
          Icons.support_agent_outlined,
          size: 34,
          color: Color(0xff086fe8),
        ),
        const SizedBox(height: 10),
        const Text(
          'Verified academy contact details will be published here.',
          style: TextStyle(
            fontSize: 14,
            height: 1.55,
            color: Color(0xff65718a),
          ),
        ),
      ],
    );
  }
}
