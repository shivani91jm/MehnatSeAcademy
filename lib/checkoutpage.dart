import 'package:flutter/material.dart';
import 'package:mehnatse_product/models/course/Course.dart';
import 'package:mehnatse_product/pages/PaymentSection.dart';
import 'package:mehnatse_product/pages/ProductSection.dart';
import 'package:mehnatse_product/pages/WebsiteFooter.dart';
import 'package:mehnatse_product/pages/widget/AcademyHeader.dart';
import 'package:mehnatse_product/pages/widget/AnimatedBlueBackground.dart';

class CheckoutPage extends StatelessWidget {
  final Course product;

  const CheckoutPage({super.key, required this.product});

  static const _navy = Color(0xff092b70);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: dark
                ? const AnimatedBlueBackground()
                : Image.asset('assets/images/home_bg.png', fit: BoxFit.cover),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mobile = constraints.maxWidth < 650;
                final horizontal = mobile ? 16.0 : constraints.maxWidth < 1050 ? 24.0 : 48.0;
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const AcademyHeader(),
                            const SizedBox(height: 30),
                            const Text('Complete your enrollment',
                              style: TextStyle(color: _navy, fontSize: 30, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 7),
                            const Text('You are one step away from starting your learning journey.',
                              style: TextStyle(color: Color(0xff496481), fontSize: 14)),
                            const SizedBox(height: 22),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1280),
                                child: mobile
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        ProductItem(product: product),
                                        const SizedBox(height: 18),
                                        PaymentSection(product: product),
                                      ],
                                    )
                                  : Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(flex: 6, child: ProductItem(product: product)),
                                        const SizedBox(width: 24),
                                        SizedBox(width: 390, child: PaymentSection(product: product)),
                                      ],
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const WebsiteFooter(),
                    ],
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
