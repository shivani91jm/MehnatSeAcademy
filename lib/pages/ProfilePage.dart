import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/controller/my_courses_controller.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = '', email = '', mobile = '', userType = 'Student';
  bool loading = true;
  bool authenticated = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var loggedIn = false;
    Map<String, String?> profile = {};
    try {
      loggedIn = await AuthRepository().isLoggedIn();
      if (loggedIn) profile = await AuthRepository().sessionProfile();
    } catch (_) {
      // A storage read failure must never leave the profile in a blank state.
      loggedIn = false;
    }
    if (!mounted) return;
    setState(() {
      authenticated = loggedIn;
      name = (profile['name']?.trim().isNotEmpty == true)
          ? profile['name']!
          : 'Mehnat Se Student';
      email = profile['email'] ?? 'student@mehnatse.com';
      mobile = profile['mobile'] ?? 'Not added';
      userType = profile['userType'] ?? 'Student';
      loading = false;
    });
  }

  Future<void> _logout() async {
    if (Get.isRegistered<CartController>()) {
      await Get.find<CartController>().clearForLogout();
    }
    await AuthRepository().clearSession();
    if (Get.isRegistered<MyCoursesController>()) {
      Get.find<MyCoursesController>().clearPurchasedState();
    }
    if (!mounted) return;
    Get.offAllNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobileLayout = width < 680;
    return CoursePageShell(
      title: 'My Profile',
      glassContent: false,
      content: loading
          ? const SizedBox(height: 280, child: Center(child: CircularProgressIndicator(color: Color(0xff0875ee))))
          : !authenticated
              ? _guestProfile()
              : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _glass(
                      padding: EdgeInsets.all(mobileLayout ? 18 : 28),
                      child: mobileLayout
                          ? Column(children: [_identity(center: true), const SizedBox(height: 20), _quickActions(stacked: true)])
                          : Row(children: [
                              Expanded(child: _identity(center: false)),
                              const SizedBox(width: 24),
                              SizedBox(width: 220, child: _quickActions(stacked: true)),
                            ]),
                    ),
                    const SizedBox(height: 18),
                    if (mobileLayout)
                      Column(children: [
                        _detailsCard(),
                        const SizedBox(height: 18),
                        _learningCard(),
                      ])
                    else
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(flex: 3, child: _detailsCard()),
                        const SizedBox(width: 18),
                        Expanded(flex: 2, child: _learningCard()),
                      ]),
                    const SizedBox(height: 18),
                    _glass(
                      padding: const EdgeInsets.all(20),
                      child: Row(children: [
                        const Icon(Icons.shield_outlined, color: Color(0xff0875ee), size: 27),
                        const SizedBox(width: 12),
                        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Your account is protected', style: TextStyle(color: Color(0xff092b70), fontWeight: FontWeight.w800)),
                          SizedBox(height: 4),
                          Text('Profile information is stored securely for this demo session.', style: TextStyle(color: Color(0xff496481), fontSize: 12)),
                        ])),
                        if (DemoMode.enabled) _pill('DEMO ACCOUNT'),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _guestProfile() => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: _glass(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xff0875ee), Color(0xff54c5ff)]),
              ),
              child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome to Mehnat Se Academy',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xff092b70), fontSize: 23, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sign in or create your free account to access your profile, courses and learning progress.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xff496481), height: 1.5),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.login),
                icon: const Icon(Icons.login_rounded),
                label: const Text('Login'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0875ee),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.register),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Create account / Register'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xff0875ee),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _identity({required bool center}) => Row(
    mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
    children: [
      Container(
        width: 76, height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xff0875ee), Color(0xff54c5ff)]),
          boxShadow: [BoxShadow(color: const Color(0xff0875ee).withOpacity(.22), blurRadius: 22, offset: const Offset(0, 8))],
        ),
        child: Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'M', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900))),
      ),
      const SizedBox(width: 17),
      Flexible(child: Column(
        crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xff092b70), fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xff496481), fontSize: 13)),
          const SizedBox(height: 9),
          _pill(userType.toUpperCase()),
        ],
      )),
    ],
  );

  Widget _quickActions({required bool stacked}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElevatedButton.icon(
        onPressed: () => Get.toNamed(AppRoutes.profileSettings),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Edit profile'),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0875ee), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: _logout,
        icon: const Icon(Icons.logout, size: 18, color: Color(0xffd34c59)),
        label: const Text('Sign out', style: TextStyle(color: Color(0xffd34c59))),
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: const BorderSide(color: Color(0xffffcbd0)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
    ],
  );

  Widget _detailsCard() => _glass(
    padding: const EdgeInsets.all(22),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle(Icons.person_outline, 'Personal information', 'Your registered account details'),
      const SizedBox(height: 20),
      _detail(Icons.badge_outlined, 'Full name', name),
      const Divider(height: 24, color: Color(0xffe3effc)),
      _detail(Icons.email_outlined, 'Email address', email),
      const Divider(height: 24, color: Color(0xffe3effc)),
      _detail(Icons.phone_outlined, 'Mobile number', mobile),
    ]),
  );

  Widget _learningCard() => _glass(
    padding: const EdgeInsets.all(22),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle(Icons.auto_stories_outlined, 'Learning space', 'Continue your preparation'),
      const SizedBox(height: 17),
      _actionTile(Icons.menu_book_rounded, 'My courses', 'View your enrolled courses', () => Get.toNamed(AppRoutes.myCourses)),
      const Divider(height: 20, color: Color(0xffe3effc)),
      _actionTile(Icons.tune_rounded, 'Profile settings', 'Update your personal details', () => Get.toNamed(AppRoutes.profileSettings)),
    ]),
  );

  Widget _sectionTitle(IconData icon, String title, String subtitle) => Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xffe8f3ff), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: const Color(0xff0875ee))),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Color(0xff092b70), fontWeight: FontWeight.w900, fontSize: 17)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Color(0xff66809c), fontSize: 11)),
    ])),
  ]);

  Widget _detail(IconData icon, String label, String value) => Row(children: [
    Icon(icon, color: const Color(0xff398de7), size: 21),
    const SizedBox(width: 13),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xff66809c), fontSize: 11, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(value.isEmpty ? 'Not added' : value, style: const TextStyle(color: Color(0xff173c70), fontSize: 14, fontWeight: FontWeight.w700)),
    ])),
  ]);

  Widget _actionTile(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xffe8f3ff), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: const Color(0xff0875ee))),
    title: Text(title, style: const TextStyle(color: Color(0xff173c70), fontWeight: FontWeight.w800, fontSize: 13)),
    subtitle: Text(subtitle, style: const TextStyle(color: Color(0xff66809c), fontSize: 11)),
    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Color(0xff6b91b8)),
    onTap: onTap,
  );

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: const Color(0xffe7f3ff), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xffc5e3ff))),
    child: Text(text, style: const TextStyle(color: Color(0xff0875ee), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: .7)),
  );

  Widget _glass({required Widget child, required EdgeInsets padding}) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withOpacity(.94), const Color(0xffeaf4ff).withOpacity(.88)]),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(.95), width: 1.3),
          boxShadow: [BoxShadow(color: const Color(0xff0875ee).withOpacity(.08), blurRadius: 22, offset: const Offset(0, 9))],
        ),
        child: child,
      ),
    ),
  );
}
