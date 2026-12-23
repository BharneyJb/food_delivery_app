import 'package:flutter/material.dart';

import '../../data/menu.dart';
import '../../models/cart_line.dart';
import '../../models/dish.dart';
import '../../state/app_store.dart';
import '../../theme.dart';
import '../../widgets/empty_message.dart';
import '../../widgets/main_button.dart';
import '../../widgets/quantity_stepper.dart';
import '../../widgets/screen_title.dart';
import '../../widgets/totals_panel.dart';
import '../checkout/checkout.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ScreenTitle('Your cart'),
            Expanded(
              child: store.cart.isEmpty
                  ? const EmptyMessage(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Nothing here yet',
                      detail: 'Go back to the menu and tap + on a dish.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      children: [
                        for (final line in store.cart)
                          _CartRow(
                            key: ValueKey((line.dish.id, line.option?.label)),
                            line: line,
                          ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.ink,
                              minimumSize: const Size(0, AppSizes.tapTarget),
                              padding: const EdgeInsets.only(right: 12),
                              textStyle: AppText.body(15, weight: 600),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 22),
                            label: const Text('Add something else'),
                          ),
                        ),
                      ],
                    ),
            ),
            if (store.cart.isNotEmpty)
              TotalsPanel(
                rows: [
                  ('Subtotal', store.cartCents),
                  ('Delivery', deliveryCents),
                ],
                totalCents: store.totalCents,
                action: MainButton(
                  label: 'Go to checkout',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({super.key, required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.photoRadius),
            child: Image.asset(
              line.dish.photo,
              width: 96,
              height: 96,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.dish.name, style: AppText.display(19)),
                if (line.option case final option?)
                  Text(
                    option.label,
                    style: AppText.body(14, color: AppColors.muted),
                  ),
                const SizedBox(height: 4),
                // Large text puts the stepper on a line of its own.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formatPrice(line.totalCents),
                        style: AppText.body(16, weight: 700),
                      ),
                      QuantityStepper(
                        quantity: line.quantity,
                        canRemove: true,
                        onChanged: (quantity) =>
                            store.setQuantity(line, quantity),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
