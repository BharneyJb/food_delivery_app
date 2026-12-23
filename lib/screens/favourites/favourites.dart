import 'package:flutter/material.dart';

import '../../state/app_store.dart';
import '../../widgets/cart_bar.dart';
import '../../widgets/dish_row.dart';
import '../../widgets/empty_message.dart';
import '../../widgets/screen_title.dart';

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
            const ScreenTitle('Favourites'),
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
