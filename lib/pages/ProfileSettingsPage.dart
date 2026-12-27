import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/controller/app_theme_controller.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  Map<String, String?> profile = const {};
  bool darkMode = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    darkMode = Get.find<AppThemeController>().isDarkMode;
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final result = await AuthRepository().sessionProfile();
    if (!mounted) return;
    setState(() {
      profile = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CoursePageShell(
      title: 'Profile Settings',
      content: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Account details', style: TextStyle(color: Color(0xff092b70), fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    const Text('These details are read from your signed-in account.', style: TextStyle(color: Color(0xff496481))),
                    const SizedBox(height: 20),
                    if (loading)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      _detail('Full name', profile['name']),
                      _detail('Email address', profile['email']),
                      _detail('Mobile number', profile['mobile']),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Preferences', style: TextStyle(color: Color(0xff092b70), fontSize: 20, fontWeight: FontWeight.w900)),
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
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _panel(
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: Color(0xff0875ee), size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'For changes to your registered name, email or mobile number, contact academy support. Account changes are not simulated or saved only on this device.',
                        style: TextStyle(color: Color(0xff496481), fontSize: 12, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String? value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          initialValue: value?.trim().isNotEmpty == true ? value : 'Not provided',
          readOnly: true,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.person_outline, color: Color(0xff0875ee)),
            filled: true,
            fillColor: Colors.white.withOpacity(.8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );

  Widget _panel({required Widget child}) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white.withOpacity(.92), const Color(0xffe7f2ff).withOpacity(.84)]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xffc5e3ff)),
              boxShadow: [BoxShadow(color: const Color(0xff0875ee).withOpacity(.08), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: child,
          ),
        ),
      );
}
