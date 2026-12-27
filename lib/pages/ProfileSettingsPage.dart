import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/controller/app_theme_controller.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});
  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final mobile = TextEditingController();
  bool notifications = true;
  bool darkMode = false;

  @override
  void initState() {
    super.initState();
    darkMode = Get.find<AppThemeController>().isDarkMode;
    AuthRepository().sessionProfile().then((p) {
      if (!mounted) return;
      name.text = p['name'] ?? '';
      email.text = p['email'] ?? '';
      mobile.text = p['mobile'] ?? '';
      setState(() {});
    });
  }

  @override
  void dispose() {
    name.dispose(); email.dispose(); mobile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Profile Settings',
      content: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Personal details', style: TextStyle(color: Color(0xff092b70), fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('Manage the details shown on your academy profile.', style: TextStyle(color: Color(0xff496481))),
                const SizedBox(height: 20),
                _field('Full name', name, Icons.person_outline),
                const SizedBox(height: 13),
                _field('Email address', email, Icons.email_outlined),
                const SizedBox(height: 13),
                _field('Mobile number', mobile, Icons.phone_outlined),
                const SizedBox(height: 18),
                SizedBox(width: double.infinity, child: ElevatedButton.icon(
                  onPressed: () async {
                    if (DemoMode.enabled) {
                      await DemoMode.storage.write(key: 'user_name', value: name.text.trim());
                      await DemoMode.storage.write(key: 'user_email', value: email.text.trim());
                      await DemoMode.storage.write(key: 'user_mobile', value: mobile.text.trim());
                      Get.snackbar('Demo profile updated', 'Sample profile details saved on this device.');
                    }
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save profile details'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0875ee), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                )),
              ]),
            ),
            const SizedBox(height: 18),
            _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Preferences', style: TextStyle(color: Color(0xff092b70), fontSize: 20, fontWeight: FontWeight.w900)),
              SwitchListTile(contentPadding: EdgeInsets.zero, value: notifications, activeColor: const Color(0xff0875ee), onChanged: (v) => setState(() => notifications = v), title: const Text('Learning notifications'), subtitle: const Text('Class reminders and course updates')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: darkMode,
                activeColor: const Color(0xff0875ee),
                onChanged: (value) async {
                  setState(() => darkMode = value);
                  await Get.find<AppThemeController>().setDarkMode(value);
                },
                title: const Text('Dark mode'),
                subtitle: const Text('Use your preferred appearance across the app'),
              ),
            ])),
            const SizedBox(height: 18),
            _panel(child: const Row(children: [
              Icon(Icons.shield_outlined, color: Color(0xff0875ee), size: 28),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Account security', style: TextStyle(color: Color(0xff092b70), fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('Password and verification controls will be connected when production authentication is enabled.', style: TextStyle(color: Color(0xff496481), fontSize: 12, height: 1.4)),
              ])),
            ])),
          ]),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, IconData icon) => TextField(
    controller: controller,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: const Color(0xff0875ee)), filled: true, fillColor: Colors.white.withOpacity(.8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xffc5e3ff)))),
  );

  Widget _panel({required Widget child}) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white.withOpacity(.92), const Color(0xffe7f2ff).withOpacity(.84)]), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xffc5e3ff)), boxShadow: [BoxShadow(color: const Color(0xff0875ee).withOpacity(.08), blurRadius: 20, offset: const Offset(0, 8))]),
      child: child,
    )),
  );
}
