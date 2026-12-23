import 'package:flutter/material.dart';

import '../../models/dish.dart';
import '../../models/order.dart';
import '../../state/app_store.dart';
import '../../state/order_tracker.dart';
import '../../theme.dart';
import '../../widgets/main_button.dart';
import '../../widgets/round_button.dart';
import '../cart/cart.dart';
import 'widget/delivery_scene.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.tracker});

  final OrderTracker tracker;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: tracker,
        builder: (context, _) {
          final delivered = tracker.stage == OrderStage.delivered;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _Header(tracker: tracker),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final stage in OrderStage.values)
                            _Step(tracker: tracker, stage: stage),
                          const SizedBox(height: 16),
                          const _RiderCard(),
                          const SizedBox(height: 20),
                          _Receipt(order: tracker.order),
                          const SizedBox(height: 16),
                          Text(
                            'This is a demo order, sped up to take a minute.',
                            style: AppText.body(14, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (delivered)
                SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: MainButton(
                      label: 'Order again',
                      amount: formatPrice(tracker.order.totalCents),
                      onPressed: () {
                        StoreScope.of(context).orderAgain(tracker.order);
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const CartScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.tracker});

  final OrderTracker tracker;

  @override
  Widget build(BuildContext context) {
    final arrival = formatTime(tracker.order.arrivesAt);
    final minutes = tracker.minutesAway;
    final (title, detail) = switch (tracker.stage) {
      OrderStage.cooking => (
        'Here by $arrival',
        'Thanks! We’re cooking it now',
      ),
      OrderStage.packed => ('Here by $arrival', 'Tobi is picking it up'),
      OrderStage.onTheWay => (
        'Here by $arrival',
        'Tobi is $minutes ${minutes == 1 ? 'minute' : 'minutes'} away',
      ),
      OrderStage.delivered => ('Enjoy your meal', 'Delivered at $arrival'),
    };
    return ColoredBox(
      color: AppColors.butter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RoundButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back to menu',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: AppText.display(44, weight: 800, height: 1),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    liveRegion: true,
                    child: Text(detail, style: AppText.body(17, weight: 500)),
                  ),
                ],
              ),
            ),
          ),
          DeliveryScene(ride: tracker.ride),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.tracker, required this.stage});

  final OrderTracker tracker;
  final OrderStage stage;

  @override
  Widget build(BuildContext context) {
    final delivered = tracker.stage == OrderStage.delivered;
    final done = delivered || stage.index < tracker.stage.index;
    final current = !delivered && stage == tracker.stage;
    final label = switch (stage) {
      OrderStage.cooking => done ? 'Order placed' : 'Cooking your order',
      OrderStage.packed => 'Packed',
      OrderStage.onTheWay => 'On the way',
      OrderStage.delivered => 'Delivered',
    };
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? AppColors.ink
                    : current
                    ? AppColors.tomato
                    : null,
                border: current
                    ? Border.all(color: AppColors.coral, width: 8)
                    : done
                    ? null
                    : Border.all(color: AppColors.muted, width: 2),
              ),
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                      semanticLabel: 'Done',
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppText.body(
                  17,
                  weight: current ? 700 : 500,
                  color: done || current ? AppColors.ink : AppColors.muted,
                ),
              ),
            ),
            Text(
              formatTime(tracker.startOf(stage)),
              style: AppText.body(15, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.coral,
              child: Text('T', style: AppText.display(24, weight: 700)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tobi, your rider', style: AppText.display(18)),
                Text(
                  'Red scooter, 4.9 rating',
                  style: AppText.body(15, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {int weight = 400}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: AppText.body(15, weight: weight)),
          ),
          const SizedBox(width: 12),
          Text(value, style: AppText.body(15, weight: weight)),
        ],
      ),
    );
    final count = order.itemCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count == 1 ? '1 item' : '$count items',
          style: AppText.display(18),
        ),
        const SizedBox(height: 6),
        for (final line in order.lines)
          row(
            [
              '${line.quantity} × ${line.dish.name}',
              if (line.option case final option?) option.label.toLowerCase(),
            ].join(', '),
            formatPrice(line.totalCents),
          ),
        row('Total with delivery', formatPrice(order.totalCents), weight: 700),
        const SizedBox(height: 6),
        Text(
          '${order.payment.label}. To ${order.address.street}.',
          style: AppText.body(15, color: AppColors.muted),
        ),
      ],
    );
  }
}
