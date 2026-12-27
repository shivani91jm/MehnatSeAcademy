import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mehnatse_product/config/demo_mode.dart';
import 'package:mehnatse_product/controller/cart_controller.dart';
import 'package:mehnatse_product/network/ApiConfig.dart';
import 'package:mehnatse_product/routes/app_routes.dart';

class CheckoutView extends GetView<CartController> {
  const CheckoutView({super.key});

  static const navy = Color(0xff092b70);
  static const blue = Color(0xff0875ee);
  static const slate = Color(0xff496481);
  static const border = Color(0xffd7e9fb);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f8ff),
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(.96),
        foregroundColor: navy,
        elevation: 0,
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.w900, color: navy),
        ),
        actions: [
          Obx(() => Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Center(
                  child: Text(
                    '${controller.itemCount} ${controller.itemCount == 1 ? 'course' : 'courses'}',
                    style: const TextStyle(
                      color: slate,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xfff8fbff), Color(0xffeaf3ff)],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Obx(() {
              if (!controller.isReady.value) {
                return const Center(
                  child: CircularProgressIndicator(color: blue),
                );
              }
              if (controller.items.isEmpty) return _emptyCart(context);
              return LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;
                  final pad = constraints.maxWidth < 600
                      ? 16.0
                      : constraints.maxWidth < 1100
                          ? 24.0
                          : 42.0;
                  if (wide) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1320),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(pad, 24, pad, 28),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  child: _cartItems(context),
                                ),
                              ),
                              const SizedBox(width: 24),
                              SizedBox(width: 370, child: _summary(context)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(pad, 20, pad, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _cartItems(context),
                        const SizedBox(height: 20),
                        _summary(context),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _cartItems(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your learning cart',
          style: TextStyle(
            color: navy,
            fontSize: 25,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Review your selected courses before secure checkout.',
          style: TextStyle(color: slate, fontSize: 13),
        ),
        const SizedBox(height: 18),
        ...controller.items.map((course) {
          final image = _imageUrl(course.image);
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.90),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: blue.withOpacity(.06),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: SizedBox(
                    width: 104,
                    height: 94,
                    child: image.isEmpty
                        ? _imageFallback()
                        : Image.network(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imageFallback(),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.category.isEmpty ? 'COURSE' : course.category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: blue,
                          fontSize: 9,
                          letterSpacing: .7,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: navy,
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        course.teacherName.trim().isEmpty
                            ? 'Mehnat Se Faculty'
                            : course.teacherName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: slate, fontSize: 11),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '₹${course.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove course',
                  onPressed: () => controller.removeCourse(course.id),
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xffc2413b)),
                ),
              ],
            ),
          );
        }),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: controller.browseCourses,
            icon: const Icon(Icons.add_rounded, size: 19),
            label: const Text('+ Add More Courses'),
            style: OutlinedButton.styleFrom(
              foregroundColor: blue,
              side: const BorderSide(color: Color(0xffa9d1fb)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(.08),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: blue, size: 21),
              SizedBox(width: 9),
              Text(
                'Order summary',
                style: TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xfffff7df),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xffffdf8a)),
            ),
            child: const Row(children: [
              Icon(Icons.science_outlined, color: Color(0xff946200), size: 17),
              SizedBox(width: 7),
              Expanded(child: Text(
                'TEST PAYMENT MODE · Sandbox credentials only. No live Razorpay keys are accepted.',
                style: TextStyle(color: Color(0xff805900), fontSize: 10, fontWeight: FontWeight.w800),
              )),
            ]),
          ),
          const SizedBox(height: 18),
          _summaryRow('Courses (${controller.itemCount})',
              '₹${controller.subtotal.toStringAsFixed(2)}'),
          _summaryRow('Bundle / coupon discount',
              '- ₹${controller.discount.toStringAsFixed(2)}'),
          _summaryRow('GST (5%)', '₹${controller.taxAmount.toStringAsFixed(2)}'),
          const SizedBox(height: 10),
          TextField(
            onChanged: controller.setCouponCode,
            decoration: InputDecoration(
              hintText: 'Coupon code',
              prefixIcon: const Icon(Icons.local_offer_outlined, color: blue),
              filled: true,
              fillColor: const Color(0xfff4f9ff),
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: border),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Coupon discounts are applied only when validated by the payment server.',
            style: TextStyle(color: slate, fontSize: 10, height: 1.35),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: border),
          ),
          _summaryRow(
            'Total payable',
            '₹${controller.total.toStringAsFixed(2)}',
            strong: true,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xffedf6ff),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: blue, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Course access is unlocked only after server-side payment signature verification.',
                    style: TextStyle(color: slate, fontSize: 10, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: controller.isCheckingOut.value
                  ? null
                  : controller.startBulkCheckout,
              icon: controller.isCheckingOut.value
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.lock_outline_rounded, size: 18),
              label: Text(
                controller.isCheckingOut.value
                    ? 'Preparing secure checkout...'
                    : 'Proceed to Pay (${controller.itemCount} Courses)',
                maxLines: 1,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xffb9cce1),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          if (DemoMode.enabled) ...[
            const SizedBox(height: 9),
            const Text(
              'Demo mode: payments are disabled. Your cart remains saved.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xff9a5b12),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Secure payment powered by Razorpay',
              style: TextStyle(
                color: Color(0xff71869d),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: strong ? navy : slate,
                fontSize: strong ? 14 : 12,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: navy,
              fontSize: strong ? 19 : 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCart(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.92),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: blue.withOpacity(.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: Color(0xffe8f2ff),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shopping_cart_outlined, color: blue, size: 36),
              ),
              const SizedBox(height: 18),
              const Text(
                'Your cart is empty',
                style: TextStyle(color: navy, fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add a course to your cart and come back here whenever you are ready to checkout.',
                textAlign: TextAlign.center,
                style: TextStyle(color: slate, height: 1.5, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.courses),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Browse Courses'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _imageUrl(String source) {
    final value = source.trim();
    if (value.isEmpty) return '';
    if (value.startsWith('https://') || value.startsWith('http://')) return value;
    final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base/${value.replaceFirst(RegExp(r'^/+'), '')}';
  }

  Widget _imageFallback() => Container(
        color: const Color(0xffe8f2ff),
        alignment: Alignment.center,
        child: const Icon(Icons.menu_book_rounded, color: blue, size: 34),
      );
}
