import 'package:flutter/material.dart';

import '../models/dish.dart';
import '../state/app_store.dart';
import '../theme.dart';

/// Shows what is in the cart. Slides in with the first item.
class CartBar extends StatelessWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final count = store.cartCount;
    final style = AppText.display(18).copyWith(color: Colors.white);
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: count == 0
          ? const SizedBox(width: double.infinity)
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Container(
                constraints: const BoxConstraints(minHeight: 60),
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tomato,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text('$count in your cart', style: style)),
                    Text(formatPrice(store.cartCents), style: style),
                  ],
                ),
              ),
            ),
    );
  }
}
