import 'package:flutter/material.dart';

import '../../state/app_store.dart';
import '../../theme.dart';
import '../../widgets/cart_bar.dart';
import '../../widgets/dish_row.dart';
import '../../widgets/empty_message.dart';
import '../../widgets/round_button.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dishes = StoreScope.of(context).favourites;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  RoundButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back',
                    color: AppColors.blush,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Favourites',
                      style: AppText.display(30, weight: 700, height: 1.1),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: dishes.isEmpty
                  ? const EmptyMessage(
                      icon: Icons.favorite_border_rounded,
                      title: 'No favourites yet',
                      detail: 'Open a dish and tap the heart to keep it here.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 12),
                      children: [
                        for (final dish in dishes)
                          DishRow(
                            key: ValueKey(dish.id),
                            dish: dish,
                            source: 'favourites',
                          ),
                      ],
                    ),
            ),
            const CartBar(),
          ],
        ),
      ),
    );
  }
}
