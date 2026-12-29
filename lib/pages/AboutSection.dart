import 'package:flutter/material.dart';
import 'package:mehnatse_product/core/widget/app_logo.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 720;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(child: AppLogo(width: 230)),
        const SizedBox(height: 18),
        const Text('Learning with purpose. Growing with effort.', textAlign: TextAlign.center, style: TextStyle(color: dark ? Color(0xfff4f7ff) : Color(0xff172554), fontSize: 25, height: 1.2, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        const Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 820), child: Text('Mehnat Se Academy is built around a simple belief: consistent effort, the right guidance and a supportive learning experience can help every learner move forward. Our application brings important learning activities together in one accessible place.', textAlign: TextAlign.center, style: TextStyle(color: dark ? Color(0xffa8bcd8) : Color(0xff64748b), fontSize: 14, height: 1.75)))),
        const SizedBox(height: 28),
        const _Heading('OUR VISION', 'A confident, capable and lifelong-learning community.'),
        const SizedBox(height: 12),
        const _InfoCard(icon: Icons.visibility_rounded, title: 'Our Vision', accent: Color(0xff6655d9), body: 'We aspire to make meaningful learning more accessible and engaging. We want learners to feel confident taking the next step, build strong habits and use knowledge to create better opportunities for themselves.'),
        const SizedBox(height: 14),
        const _Heading('OUR MISSION', 'Turn everyday effort into measurable progress.'),
        const SizedBox(height: 12),
        const _InfoCard(icon: Icons.flag_rounded, title: 'Our Mission', accent: Color(0xff0b83c6), body: 'Our mission is to provide a clear, supportive and student-focused digital learning experience. We aim to bring learning resources, live interaction, practice opportunities and progress information into a convenient experience that encourages regular study.'),
        const SizedBox(height: 28),
        const _Heading('FACILITIES AND STUDENT SUPPORT', 'Helpful tools designed around the learning journey.'),
        const SizedBox(height: 14),
        Wrap(spacing: 14, runSpacing: 14, children: [
          _FacilityCard(icon: Icons.video_library_rounded, title: 'Learning access', body: 'A convenient place to access available learning content.', compact: compact),
          _FacilityCard(icon: Icons.live_tv_rounded, title: 'Live interaction', body: 'Join available live sessions and connect with the classroom.', compact: compact),
          _FacilityCard(icon: Icons.quiz_rounded, title: 'Practice and assessment', body: 'Use available tests to practise and review your performance.', compact: compact),
          _FacilityCard(icon: Icons.insights_rounded, title: 'Progress awareness', body: 'Review available activity and performance information.', compact: compact),
          _FacilityCard(icon: Icons.devices_rounded, title: 'Flexible access', body: 'A responsive experience across supported screen sizes.', compact: compact),
          _FacilityCard(icon: Icons.support_agent_rounded, title: 'Learner support', body: 'A clear route to academy information and assistance.', compact: compact),
        ]),
        const SizedBox(height: 28),
        const _Heading('ABOUT OUR APPLICATION', 'Your learning activities, brought together.'),
        const SizedBox(height: 12),
        const _InfoCard(icon: Icons.phone_android_rounded, title: 'A connected learning companion', accent: Color(0xffd39b16), body: 'The Mehnat Se application is designed to make the learning experience easier to navigate. Depending on the services made available by the academy, learners can sign in, explore their learning area, access content, join live classes, attempt practice tests and review the progress information available to their account.'),
        const SizedBox(height: 28),
        const _Heading('OUR APPROACH AND VALUES', 'The principles behind every learning experience.'),
        const SizedBox(height: 14),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: compact ? 1 : 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: compact ? 4.0 : 2.8, children: const [
          _ValueTile(icon: Icons.people_alt_rounded, title: 'Student first', body: 'Keep the learner experience clear, respectful and easy to use.'),
          _ValueTile(icon: Icons.calendar_month_rounded, title: 'Consistency', body: 'Encourage steady effort and regular learning habits.'),
          _ValueTile(icon: Icons.lightbulb_outline_rounded, title: 'Clarity', body: 'Make learning activities and available progress easy to understand.'),
          _ValueTile(icon: Icons.verified_user_outlined, title: 'Integrity', body: 'Communicate honestly about features, information and results.'),
        ]),
        const SizedBox(height: 24),
        Container(padding: EdgeInsets.all(compact ? 20 : 28), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xff172554), Color(0xff3155d9)])), child: const Column(children: [
          Icon(Icons.auto_awesome_rounded, color: Color(0xffffd45c), size: 30),
          SizedBox(height: 12),
          Text('परिश्रम और लगन से सफलता की ओर', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
          SizedBox(height: 8),
          Text('Every step forward begins with the decision to keep learning.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
        ])),
      ]);
    });
  }
}

class _Heading extends StatelessWidget {
  final String eyebrow, title;
  const _Heading(this.eyebrow, this.title);
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(eyebrow, style: TextStyle(color: dark ? const Color(0xffb9c5ff) : const Color(0xff3155d9), fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    Text(title, style: TextStyle(color: dark ? const Color(0xfff4f7ff) : const Color(0xff172554), fontSize: 20, height: 1.25, fontWeight: FontWeight.w900)),
  ]);
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon; final String title, body; final Color accent;
  const _InfoCard({required this.icon, required this.title, required this.body, required this.accent});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: (dark ? const Color(0xff173454) : Colors.white).withOpacity(.88), borderRadius: BorderRadius.circular(20), border: Border.all(color: dark ? const Color(0x665e91c8) : const Color(0xffdbeafe))), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(width: 48, height: 48, decoration: BoxDecoration(color: accent.withOpacity(.11), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: accent)),
    const SizedBox(width: 16),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: dark ? const Color(0xfff4f7ff) : const Color(0xff172554), fontWeight: FontWeight.w900, fontSize: 17)),
      const SizedBox(height: 7),
      Text(body, style: TextStyle(color: dark ? const Color(0xffa8bcd8) : const Color(0xff64748b), height: 1.65, fontSize: 13)),
    ])),
  ]));
  }
}

class _FacilityCard extends StatelessWidget {
  final IconData icon; final String title, body; final bool compact;
  const _FacilityCard({required this.icon, required this.title, required this.body, required this.compact});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(width: compact ? double.infinity : 290, child: Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: (dark ? const Color(0xff173454) : Colors.white).withOpacity(.84), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xffdbeafe))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: dark ? const Color(0xffb9c5ff) : const Color(0xff3155d9), size: 25), const SizedBox(height: 12),
    Text(title, style: TextStyle(color: dark ? const Color(0xfff4f7ff) : const Color(0xff172554), fontWeight: FontWeight.w900)),
    const SizedBox(height: 6), Text(body, style: TextStyle(color: dark ? const Color(0xffa8bcd8) : const Color(0xff64748b), fontSize: 12, height: 1.55)),
  ])));
  }
}

class _ValueTile extends StatelessWidget {
  final IconData icon; final String title, body;
  const _ValueTile({required this.icon, required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: (dark ? const Color(0xff173454) : Colors.white).withOpacity(.84), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xffdbeafe))), child: Row(children: [
    Icon(icon, color: const Color(0xff3155d9), size: 25), const SizedBox(width: 13),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(title, style: TextStyle(color: dark ? const Color(0xfff4f7ff) : const Color(0xff172554), fontWeight: FontWeight.w900)),
      const SizedBox(height: 4), Text(body, style: TextStyle(color: dark ? const Color(0xffa8bcd8) : const Color(0xff64748b), fontSize: 12, height: 1.4)),
    ])),
  ]));
  }
}
