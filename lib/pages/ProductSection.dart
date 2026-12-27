import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mehnatse_product/models/course/Course.dart';

class ProductItem extends StatelessWidget {
  final Course product;
  const ProductItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
        child: Container(
          padding: EdgeInsets.all(mobile ? 16 : 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white.withOpacity(.91), const Color(0xffe7f2ff).withOpacity(.82)],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xffc5e3ff), width: 1.4),
            boxShadow: [BoxShadow(color: const Color(0xff086fe8).withOpacity(.09), blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: mobile ? 16 / 8 : 16 / 9,
                  child: Image.network(
                    product.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xffdcecff),
                      child: const Icon(Icons.menu_book_rounded, color: Color(0xff086fe8), size: 54),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(color: const Color(0xffe0efff), borderRadius: BorderRadius.circular(99)),
                child: const Text('COURSE ENROLLMENT', style: TextStyle(color: Color(0xff086fe8), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
              const SizedBox(height: 12),
              Text(product.title, style: const TextStyle(color: Color(0xff092b70), fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Get structured lessons, guided practice and course resources in one place.',
                style: TextStyle(color: Color(0xff496481), fontSize: 13, height: 1.55)),
              const SizedBox(height: 20),
              const _IncludedItem(icon: Icons.ondemand_video_rounded, text: 'Access to course lessons'),
              const SizedBox(height: 11),
              const _IncludedItem(icon: Icons.menu_book_rounded, text: 'Learning material and practice'),
              const SizedBox(height: 11),
              const _IncludedItem(icon: Icons.workspace_premium_rounded, text: 'Learn at your own pace'),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.75), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xffd5e8fb))),
                child: Row(
                  children: [
                    const Expanded(child: Text('Course price', style: TextStyle(color: Color(0xff496481), fontWeight: FontWeight.w600))),
                    Text('₹${(product.price ?? 0).toStringAsFixed(2)}', style: const TextStyle(color: Color(0xff092b70), fontSize: 22, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncludedItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _IncludedItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: const Color(0xff0875ee), size: 19),
    const SizedBox(width: 10),
    Expanded(child: Text(text, style: const TextStyle(color: Color(0xff092b70), fontSize: 13, fontWeight: FontWeight.w600))),
  ]);
}
