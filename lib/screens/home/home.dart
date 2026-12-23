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

  var _category = 0;

  @override
  void initState() {
    super.initState();
    _tabs.animation!.addListener(_followTabs);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ready before they are needed, so that a switch never flashes.
    for (final banner in categoryBanners) {
      precacheImage(AssetImage(banner.photo), context);
    }
  }

  /// Picks the category that a tap leads to, or that a swipe is closest to.
  void _followTabs() {
    final category = _tabs.indexIsChanging
        ? _tabs.index
        : _tabs.animation!.value.round();
    if (category != _category) setState(() => _category = category);
  }

  @override
  void dispose() {
    _tabs.animation?.removeListener(_followTabs);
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
                    banner: categoryBanners[_category],
                    street: StoreScope.of(context).address.street,
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: CategoryBar(
                    selected: _category,
                    onSelected: _tabs.animateTo,
                  ),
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
