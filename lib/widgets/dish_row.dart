import 'package:flutter/material.dart';

import '../models/dish.dart';
import '../screens/detail/detail.dart';
import '../state/app_store.dart';
import '../theme.dart';
import 'dish_photo.dart';
import 'round_button.dart';

class DishRow extends StatelessWidget {
  const DishRow({super.key, required this.dish, required this.source});

  final Dish dish;

  /// Names the list this row is in, because a dish can be in several at once.
  final String source;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final heroTag = '$source-${dish.id}';
    final count = store.countOf(dish);
    return InkWell(
      onTap: () => Navigator.of(context).push(detailRoute(dish, heroTag)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.margin,
          vertical: 10,
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 92,
              child: DishPhoto(asset: dish.photo, heroTag: heroTag),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dish.name, style: AppText.display(19)),
                  const SizedBox(height: 2),
                  Text(
                    dish.summary,
                    style: AppText.body(14, color: AppColors.muted),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    formatPrice(dish.priceCents),
                    style: AppText.body(16, weight: 700),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Badge(
              isLabelVisible: count > 0,
              backgroundColor: AppColors.ink,
              label: Text('$count', semanticsLabel: '$count in cart'),
              child: RoundButton(
                icon: Icons.add_rounded,
                label: 'Add ${dish.name}',
                color: AppColors.butter,
                onPressed: () => store.add(dish),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
