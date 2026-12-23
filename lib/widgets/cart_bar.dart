import 'package:flutter/material.dart';

import '../models/dish.dart';
import '../screens/cart/cart.dart';
import '../state/app_store.dart';
import 'main_button.dart';

/// Leads to the cart. Slides in with the first item.
class CartBar extends StatelessWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: store.cartCount == 0
          ? const SizedBox(width: double.infinity)
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: MainButton(
                  icon: Icons.shopping_bag_outlined,
                  label: 'View cart (${store.cartCount})',
                  amount: formatPrice(store.cartCents),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const CartScreen()),
                  ),
                ),
              ),
            ),
    );
  }
}
