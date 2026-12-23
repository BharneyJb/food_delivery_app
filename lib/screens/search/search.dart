import 'package:flutter/material.dart';

import '../../data/menu.dart';
import '../../theme.dart';
import '../../widgets/cart_bar.dart';
import '../../widgets/dish_row.dart';
import '../../widgets/empty_message.dart';
import '../../widgets/round_button.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.trim();
    final results = [
      for (final dish in menu)
        if (query.isEmpty || dish.matches(query)) dish,
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  RoundButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back',
                    color: AppColors.blush,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _field()),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyMessage(
                      icon: Icons.search_off_rounded,
                      title: 'Nothing matches “$query”',
                      detail: 'Try a dish or an ingredient, such as mint.',
                    )
                  : ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.only(bottom: 12),
                      children: [
                        for (final dish in results)
                          DishRow(
                            key: ValueKey(dish.id),
                            dish: dish,
                            source: 'search',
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

  Widget _field() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      style: AppText.body(16),
      cursorColor: AppColors.tomato,
      decoration: InputDecoration(
        hintText: 'Dish or ingredient',
        hintStyle: AppText.body(16, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.blush,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.ink, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                onPressed: _controller.clear,
              ),
      ),
    );
  }
}
