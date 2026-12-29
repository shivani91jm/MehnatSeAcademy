import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/controller/app_theme_controller.dart';
import 'package:mehnatse_product/pages/course/CoursePageShell.dart';
import 'package:mehnatse_product/repositories/auth/auth_repository.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  static const _storage = FlutterSecureStorage();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  Map<String, String?> profile = const {};
  bool darkMode = false;
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    darkMode = Get.find<AppThemeController>().isDarkMode;
    _loadProfile();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final result = await AuthRepository().sessionProfile();
    if (!mounted) return;
    _name.text = result['name'] ?? '';
    _email.text = result['email'] ?? '';
    _mobile.text = result['mobile'] ?? '';
    setState(() {
      profile = result;
      loading = false;
    });
  }

  Future<void> _saveDemoProfile() async {
    if (!DemoMode.enabled || !_formKey.currentState!.validate() || saving) return;
    setState(() => saving = true);
    try {
      final updated = await DemoSessionStore.updateProfile(
        name: _name.text,
        email: _email.text,
        mobile: _mobile.text,
      );
      if (updated == null) {
        throw Exception('This email may already belong to another demo account.');
      }
      await _storage.write(key: 'user_name', value: updated['name']?.toString());
      await _storage.write(key: 'user_email', value: updated['email']?.toString());
      await _storage.write(key: 'user_mobile', value: updated['mobile']?.toString());
      if (!mounted) return;
      setState(() {
        profile = {
          'name': updated['name']?.toString(),
          'email': updated['email']?.toString(),
          'mobile': updated['mobile']?.toString(),
          'userType': updated['user_type']?.toString(),
        };
      });
      Get.snackbar('Profile saved', 'Your demo profile was saved on this device.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (error) {
      Get.snackbar('Could not save profile', error.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CoursePageShell(
      title: 'Profile Settings',
      content: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _panel(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Account details', style: TextStyle(color: Color(0xff092b70), fontSize: 20, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text(
                        DemoMode.enabled
                            ? 'Edit these local demo details. Changes stay on this browser/device.'
                            : 'These details are read from your signed-in account.',
                        style: const TextStyle(color: Color(0xff496481)),
                      ),
                      const SizedBox(height: 20),
                      if (loading)
                        const Center(child: CircularProgressIndicator())
                      else ...[
                        _field(_name, 'Full name', Icons.person_outline, enabled: DemoMode.enabled,
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null),
                        const SizedBox(height: 14),
                        _field(_email, 'Email address', Icons.email_outlined, enabled: DemoMode.enabled,
                            validator: (v) {
                              final value = v?.trim() ?? '';
                              if (!RegExp(r'^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$').hasMatch(value)) return 'Enter a valid email';
                              return null;
                            }),
                        const SizedBox(height: 14),
                        _field(_mobile, 'Mobile number', Icons.phone_outlined, enabled: DemoMode.enabled,
                            validator: (v) {
                              final value = v?.trim() ?? '';
                              if (value.isNotEmpty && !RegExp(r'^\\+?[0-9]{7,15}$').hasMatch(value)) return 'Enter a valid mobile number';
                              return null;
                            }),
                        if (DemoMode.enabled) ...[
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: saving ? null : _saveDemoProfile,
                              icon: saving
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.save_outlined),
                              label: Text(saving ? 'Saving...' : 'Save demo profile'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff0875ee),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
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
              if (!DemoMode.enabled) ...[
                const SizedBox(height: 18),
                _panel(
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: Color(0xff0875ee), size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'For changes to registered account details, contact academy support.',
                          style: TextStyle(color: Color(0xff496481), fontSize: 12, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon,
      {required bool enabled, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      readOnly: !enabled,
      keyboardType: label == 'Email address'
          ? TextInputType.emailAddress
          : label == 'Mobile number'
              ? TextInputType.phone
              : TextInputType.name,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xff0875ee)),
        filled: true,
        fillColor: Colors.white.withOpacity(.8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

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
