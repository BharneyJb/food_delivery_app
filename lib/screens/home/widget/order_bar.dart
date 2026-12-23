import 'package:flutter/material.dart';

import '../../../models/order.dart';
import '../../../state/app_store.dart';
import '../../../state/order_tracker.dart';
import '../../../theme.dart';
import '../../tracking/tracking.dart';

/// Leads back to an order that is still on its way.
class OrderBar extends StatelessWidget {
  const OrderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final tracker = store.tracker;
    if (tracker == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) {
        if (tracker.stage == OrderStage.delivered) {
          return const SizedBox.shrink();
        }
        return SafeArea(
          top: false,
          // The cart bar below, if it shows, keeps clear of the edge itself.
          bottom: store.cartCount == 0,
          minimum: EdgeInsets.only(bottom: store.cartCount == 0 ? 16 : 0),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TrackingScreen(tracker: tracker),
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.butter,
                foregroundColor: AppColors.ink,
                minimumSize: const Size.fromHeight(60),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                textStyle: AppText.display(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.delivery_dining_outlined, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Here by ${formatTime(tracker.order.arrivesAt)}',
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
