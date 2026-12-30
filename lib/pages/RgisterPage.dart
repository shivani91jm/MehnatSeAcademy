
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/core/ContantStrngs.dart';
import 'package:mehnatse_product/pages/LoginPage.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';
import 'package:mehnatse_product/pages/widget/AnimatedGlassCard.dart';

import '../controller/auth/register_controller.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage>
    with TickerProviderStateMixin {

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late RegisterController controller;

  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  static const navy = Color(0xFF071A35);
  static const blue = Color(0xFF087BEA);
  static const cyan = Color(0xFF00B4F0);
  static const yellow = Color(0xFFFFD76A);

  @override
  void initState() {
    super.initState();

    controller = Get.find<RegisterController>();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();

    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  void registerUser() {
    if (controller.isLoading.value) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    controller.register(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      mobile: mobileController.text.trim(),
      password: passwordController.text,
    );
  }

  // Animated input field
  Widget animatedField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController textController,
    required int index,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
    int maxLength = 100,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(25 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            controller: textController,
            keyboardType: keyboardType,
            obscureText: obscure,
            maxLength: maxLength,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              counterText: '',
              hintStyle: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
              prefixIcon: Icon(
                icon,
                color: const Color(0xFF64B5F6),
                size: 20,
              ),
              suffixIcon: suffix,
              filled: true,
              fillColor: Colors.white.withOpacity(0.09),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.22),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: cyan,
                  width: 1.7,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
            border: Border.all(
              color: yellow,
              width: 1.5,
            ),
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
                  child: Icon(
                    Icons.school,
                    size: 55,
                    color: navy,
                  ),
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

  Widget _registrationForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Create Account',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Join us and start your learning journey.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 17),

          animatedField(
            label: 'Full Name',
            hint: 'Enter your full name',
            icon: Icons.person_outline,
            textController: nameController,
            index: 0,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your name';
              }
              if (value.trim().length < 3) {
                return 'Minimum 3 characters required';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          animatedField(
            label: 'Email Address',
            hint: 'Enter your email',
            icon: Icons.email_outlined,
            textController: emailController,
            index: 1,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter email';
              }
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(value.trim())) {
                return 'Enter valid email';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          animatedField(
            label: 'Mobile Number',
            hint: 'Enter 10 digit mobile number',
            icon: Icons.phone_outlined,
            textController: mobileController,
            index: 2,
            keyboardType: TextInputType.number,
            maxLength: 10,
            validator: (value) {
              if (value == null ||
                  !RegExp(r'^[0-9]{10}) {
                return 'Enter valid 10 digit number';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          animatedField(
            label: 'Password',
            hint: 'Create password',
            icon: Icons.lock_outline,
            textController: passwordController,
            index: 3,
            obscure: obscurePassword,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  obscurePassword = !obscurePassword;
                });
              },
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Colors.white70,
                size: 19,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter password';
              }
              if (value.length < 8 ||
                  !RegExp(r'[A-Z]').hasMatch(value) ||
                  !RegExp(r'[a-z]').hasMatch(value) ||
                  !RegExp(r'[0-9]').hasMatch(value) ||
                  !RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
                return 'Use 8+ chars with uppercase, lowercase, number and symbol';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          animatedField(
            label: 'Confirm Password',
            hint: 'Re-enter password',
            icon: Icons.lock_reset_outlined,
            textController: confirmPasswordController,
            index: 4,
            obscure: obscureConfirmPassword,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  obscureConfirmPassword = !obscureConfirmPassword;
                });
              },
              icon: Icon(
                obscureConfirmPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Colors.white70,
                size: 19,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm password';
              }
              if (value != passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),

          const SizedBox(height: 17),

          // Animated Register Button
          Obx(() {
            final loading = controller.isLoading.value;

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.95, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Container(
                height: 49,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [cyan, blue],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: blue.withOpacity(0.35),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: loading ? null : registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    Contantstrngs.register,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  'Already have an account?',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.off(() => const LoginPage());
                },
                child: const Text(
                  'Login Now',
                  style: TextStyle(
                    color: yellow,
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
                final width = constraints.maxWidth;

                final mobile = width < 650;
                final tablet = width >= 650 && width < 1050;

                final cardWidth = mobile
                    ? width - 32
                    : tablet
                    ? 560.0
                    : 540.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile ? 16 : tablet ? 24 : 48,
                          vertical: 25,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 50,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 25),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      mobile ? 24 : 32,
                                    ),
                                    child: _registrationForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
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
).hasMatch(value.trim())) {
                return 'Enter valid 10 digit number';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          animatedField(
            label: 'Password',
            hint: 'Create password',
            icon: Icons.lock_outline,
            textController: passwordController,
            index: 3,
            obscure: obscurePassword,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  obscurePassword = !obscurePassword;
                });
              },
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Colors.white70,
                size: 19,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter password';
              }
              if (value.length < 6) {
                return 'Minimum 6 characters required';
              }
              return null;
            },
          ),

          const SizedBox(height: 10),

          animatedField(
            label: 'Confirm Password',
            hint: 'Re-enter password',
            icon: Icons.lock_reset_outlined,
            textController: confirmPasswordController,
            index: 4,
            obscure: obscureConfirmPassword,
            suffix: IconButton(
              onPressed: () {
                setState(() {
                  obscureConfirmPassword = !obscureConfirmPassword;
                });
              },
              icon: Icon(
                obscureConfirmPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: Colors.white70,
                size: 19,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm password';
              }
              if (value != passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),

          const SizedBox(height: 17),

          // Animated Register Button
          Obx(() {
            final loading = controller.isLoading.value;

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.95, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Container(
                height: 49,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [cyan, blue],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: blue.withOpacity(0.35),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: loading ? null : registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    Contantstrngs.register,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: Text(
                  'Already have an account?',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.off(() => const LoginPage());
                },
                child: const Text(
                  'Login Now',
                  style: TextStyle(
                    color: yellow,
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
                final width = constraints.maxWidth;

                final mobile = width < 650;
                final tablet = width >= 650 && width < 1050;

                final cardWidth = mobile
                    ? width - 32
                    : tablet
                    ? 560.0
                    : 540.0;

                return Center(
                  child: FadeTransition(
                    opacity: fadeAnimation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: mobile ? 16 : tablet ? 24 : 48,
                          vertical: 25,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 50,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _logo(),

                              const SizedBox(height: 25),

                              SizedBox(
                                width: cardWidth,
                                child: AnimatedGlassCard(
                                  child: Padding(
                                    padding: EdgeInsets.all(
                                      mobile ? 24 : 32,
                                    ),
                                    child: _registrationForm(),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              const Text(
                                'Your success is our mission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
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
