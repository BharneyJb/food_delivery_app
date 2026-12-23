import 'package:flutter/material.dart';

import '../../data/menu.dart';
import '../../state/app_store.dart';
import '../../widgets/cart_bar.dart';
import '../../widgets/dish_row.dart';
import 'widget/category_bar.dart';
import 'widget/home_header.dart';
import 'widget/order_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: menuCategories.length, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: NestedScrollView(
              headerSliverBuilder: (_, _) => [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: HomeHeader(
                    topInset: topInset,
                    street: StoreScope.of(context).address.street,
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: CategoryBar(controller: _tabs),
                ),
              ],
              body: TabBarView(
                controller: _tabs,
                children: [
                  for (final category in menuCategories)
                    ListView(
                      key: PageStorageKey(category),
                      padding: const EdgeInsets.only(bottom: 12),
                      children: [
                        for (final dish in dishesIn(category))
                          DishRow(dish: dish, source: category),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const OrderBar(),
          const CartBar(),
        ],
      ),
    );
  }
}
