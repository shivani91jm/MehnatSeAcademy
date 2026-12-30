import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/services/demo_session_store.dart';
import 'package:mehnatse_product/controller/auth/register_controller.dart';
import 'package:mehnatse_product/pages/RgisterPage.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';
import 'package:mehnatse_product/pages/widget/AnimatedGlassCard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _formKey = GlobalKey<FormState>();

  late RegisterController controller;

  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  bool obscurePassword = true;
  bool rememberMe = false;

  static const navy = Color(0xFF071A35);
  static const blue = Color(0xFF087BEA);
  static const yellow = Color(0xFFFFC928);

  @override
  void initState() {
    super.initState();

    // Existing API controller
    controller = Get.find<RegisterController>();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );

    slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _loadRememberedLogin();
    _loadRememberedLogin();
    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadRememberedLogin() async {
    try {
      final enabled = await DemoSessionStore.rememberMeEnabled();
      final identifier = await DemoSessionStore.rememberedIdentifier();
      if (!mounted) return;
      setState(() {
        rememberMe = enabled;
        if (enabled && identifier != null) emailController.text = identifier;
      });
    } catch (_) {
      // Keep login usable if local preferences cannot be read.
    }
  }

  Future<void> loginUser() async {
    if (controller.islogin.value) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    try {
      await DemoSessionStore.saveRememberMe(
        enabled: rememberMe,
        identifier: emailController.text.trim(),
      );
    } catch (_) {
      // Remember-me is optional and must not block sign-in.
    }
    await controller.login(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final identifier = TextEditingController(text: emailController.text.trim());
    final mobile = TextEditingController();
    final newPassword = TextEditingController();
    final confirmPassword = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await Get.dialog(
      AlertDialog(
        title: const Text('Reset demo password'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text(
                'Verify your registered email and mobile number, then set a new local demo password. No email or API request is sent.',
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: identifier,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Registered email'),
                validator: (v) => v == null || !RegExp(r'^[^@\\s]+@[^@\\s]+\\.[^@\\s]+ {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter email or 10-digit mobile',
              icon: Icons.email_outlined,
            ),
            validator: (value) {
              final input = value?.trim() ?? '';
              if (input.isEmpty) return 'Please enter your email or mobile number';
              final isEmail = RegExp(r'^[^@\\s]+@[^@\\s]+\\.[^@\\s]+

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: _showForgotPasswordDialog,
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : loginUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(v.trim())
                    ? 'Enter a valid email'
                    : null,
              ),
              TextFormField(
                controller: mobile,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(labelText: 'Registered 10-digit mobile'),
                validator: (v) => v == null || !RegExp(r'^[0-9]{10} {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(v.trim())
                    ? 'Enter a valid 10-digit mobile'
                    : null,
              ),
              TextFormField(
                controller: newPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
                validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters' : null,
              ),
              TextFormField(
                controller: confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm new password'),
                validator: (v) => v != newPassword.text ? 'Passwords do not match' : null,
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final success = await controller.resetDemoPassword(
                identifier: identifier.text.trim(),
                mobile: mobile.text.trim(),
                newPassword: newPassword.text,
              );
              if (Get.isDialogOpen ?? false) Get.back();
              Get.snackbar(
                success ? 'Password updated' : 'Verification failed',
                success
                    ? 'Your local demo password has been reset. You can now sign in.'
                    : 'Email and mobile number did not match a local demo account.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Reset password'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
    identifier.dispose();
    mobile.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
  }

  Widget _logo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(input);
              final isMobile = RegExp(r'^[0-9]{10}

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(v.trim())
                    ? 'Enter a valid email'
                    : null,
              ),
              TextFormField(
                controller: mobile,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(labelText: 'Registered 10-digit mobile'),
                validator: (v) => v == null || !RegExp(r'^[0-9]{10} {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(v.trim())
                    ? 'Enter a valid 10-digit mobile'
                    : null,
              ),
              TextFormField(
                controller: newPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
                validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters' : null,
              ),
              TextFormField(
                controller: confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm new password'),
                validator: (v) => v != newPassword.text ? 'Passwords do not match' : null,
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final success = await controller.resetDemoPassword(
                identifier: identifier.text.trim(),
                mobile: mobile.text.trim(),
                newPassword: newPassword.text,
              );
              if (Get.isDialogOpen ?? false) Get.back();
              Get.snackbar(
                success ? 'Password updated' : 'Verification failed',
                success
                    ? 'Your local demo password has been reset. You can now sign in.'
                    : 'Email and mobile number did not match a local demo account.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Reset password'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
    identifier.dispose();
    mobile.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
  }

  Widget _logo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(input);
              if (!isEmail && !isMobile) return 'Enter a valid email or 10-digit mobile';
              return null;
            },
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(v.trim())
                    ? 'Enter a valid email'
                    : null,
              ),
              TextFormField(
                controller: mobile,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(labelText: 'Registered 10-digit mobile'),
                validator: (v) => v == null || !RegExp(r'^[0-9]{10} {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
).hasMatch(v.trim())
                    ? 'Enter a valid 10-digit mobile'
                    : null,
              ),
              TextFormField(
                controller: newPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
                validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters' : null,
              ),
              TextFormField(
                controller: confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm new password'),
                validator: (v) => v != newPassword.text ? 'Passwords do not match' : null,
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final success = await controller.resetDemoPassword(
                identifier: identifier.text.trim(),
                mobile: mobile.text.trim(),
                newPassword: newPassword.text,
              );
              if (Get.isDialogOpen ?? false) Get.back();
              Get.snackbar(
                success ? 'Password updated' : 'Verification failed',
                success
                    ? 'Your local demo password has been reset. You can now sign in.'
                    : 'Email and mobile number did not match a local demo account.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Reset password'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
    identifier.dispose();
    mobile.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
  }

  Widget _logo() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellow, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: yellow.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(80),
            child: Image.asset(
              'assets/images/logo.jpeg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(Icons.school, size: 55, color: navy),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'MEHNAT SE ACADEMY',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'परिश्रम और लगन से सफलता दिलाने वाले संस्थान',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFFD76A),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF64B5F6), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withOpacity(0.09),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B4F0), width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Welcome Back!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sign in to continue your learning journey.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),

          const SizedBox(height: 17),

          const Text(
            'Email Address',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Password',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
                icon: Icon(
                  obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            onFieldSubmitted: (_) => loginUser(),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              SizedBox(
                height: 35,
                child: Checkbox(
                  value: rememberMe,
                  activeColor: const Color(0xFF00B4F0),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  onChanged: (value) {
                    setState(() {
                      rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const Text(
                'Remember me',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),

              const Spacer(),

              TextButton(
                onPressed: () {
                  Get.snackbar(
                    'Forgot Password',
                    'Please contact the academy for password recovery.',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF75D6FF), fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Obx(
            () => Container(
              height: 49,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4F0), Color(0xFF087BEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: blue.withOpacity(0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.islogin.value ? null : () => loginUser(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: controller.islogin.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Login to Your Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(() => const RegistrationPage());
                },
                child: const Text(
                  'Register Now',
                  style: TextStyle(
                    color: Color(0xFFFFD76A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedBlueBackground(),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final tablet =
                    constraints.maxWidth >= 650 && constraints.maxWidth < 1050;

                final cardWidth = mobile ? constraints.maxWidth - 32 : 440.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile
                              ? 16
                              : tablet
                              ? 24
                              : 48,
                          vertical: 18,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 22),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(mobile ? 21 : 30),
                                    child: _loginForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
