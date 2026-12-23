import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/dish.dart';
import '../../state/app_store.dart';
import '../../theme.dart';
import '../../widgets/dish_photo.dart';
import '../../widgets/fact.dart';
import '../../widgets/pill.dart';
import '../../widgets/round_button.dart';

/// Fades the page in while the photo tagged [heroTag] grows into place.
Route<void> detailRoute(Dish dish, String heroTag) => PageRouteBuilder(
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  pageBuilder: (_, _, _) => DetailScreen(dish: dish, heroTag: heroTag),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
);

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.dish, required this.heroTag});

  final Dish dish;
  final String heroTag;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late DishOption? _option = widget.dish.options.firstOrNull;
  int _quantity = 1;

  Dish get _dish => widget.dish;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  _scrollingContent(constraints),
                  SafeArea(bottom: false, child: _topButtons()),
                ],
              ),
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _scrollingContent(BoxConstraints constraints) {
    final photoHeight = min(constraints.maxWidth, constraints.maxHeight * .55);
    final sheetTop = photoHeight - AppSizes.sheetRadius;
    return SingleChildScrollView(
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: photoHeight,
            child: ColoredBox(
              color: AppColors.coral,
              child: DishPhoto(
                asset: _dish.widePhoto ?? _dish.photo,
                heroTag: widget.heroTag,
                radius: 0,
                label: 'Photo of ${_dish.name}',
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: sheetTop),
            constraints: BoxConstraints(
              minHeight: max(0, constraints.maxHeight - sheetTop),
            ),
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSizes.sheetRadius),
              ),
            ),
            child: _sheet(),
          ),
        ],
      ),
    );
  }

  Widget _topButtons() {
    final store = StoreScope.of(context);
    final saved = store.isFavourite(_dish);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RoundButton(
            icon: Icons.arrow_back_rounded,
            label: 'Back',
            onPressed: () => Navigator.of(context).pop(),
          ),
          RoundButton(
            icon: saved
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: saved ? AppColors.tomato : AppColors.ink,
            label: saved ? 'Remove from favourites' : 'Save to favourites',
            selected: saved,
            onPressed: () => store.toggleFavourite(_dish),
          ),
        ],
      ),
    );
  }

  Widget _sheet() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                _dish.name,
                style: AppText.display(34, weight: 700, height: 1.05),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatPrice(_dish.priceWith(_option)),
              style: AppText.display(24),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            Fact('${_dish.rating}', icon: Icons.star_rounded),
            Fact(_dish.wait, icon: Icons.schedule_rounded),
            Fact(
              '${_dish.calories} cal',
              icon: Icons.local_fire_department_outlined,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _dish.description,
          style: AppText.body(16, color: AppColors.muted, height: 1.45),
        ),
        if (_dish.optionTitle case final title?) ...[
          const SizedBox(height: 18),
          Text(title, style: AppText.display(18)),
          const SizedBox(height: 8),
          Row(
            spacing: 8,
            children: [
              for (final option in _dish.options)
                Expanded(
                  child: Pill(
                    label: option.extraCents == 0
                        ? option.label
                        : '${option.label} +${formatPrice(option.extraCents)}',
                    selected: option == _option,
                    onPressed: () => setState(() => _option = option),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Text('What’s in it', style: AppText.display(18)),
        const SizedBox(height: 4),
        Text(
          _sentence(_dish.ingredients),
          style: AppText.body(15, color: AppColors.muted),
        ),
      ],
    );
  }

  static String _sentence(List<String> items) {
    final text = items.join(', ').toLowerCase();
    return text[0].toUpperCase() + text.substring(1);
  }

  Widget _bottomBar() {
    final store = StoreScope.of(context);
    final total = formatPrice(_dish.priceWith(_option) * _quantity);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.blush,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  RoundButton(
                    icon: Icons.remove_rounded,
                    label: 'One fewer',
                    color: Colors.transparent,
                    iconColor: _quantity > 1
                        ? AppColors.ink
                        : AppColors.ink.withValues(alpha: .35),
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 22),
                    child: Text(
                      '$_quantity',
                      semanticsLabel: 'Quantity $_quantity',
                      textAlign: TextAlign.center,
                      style: AppText.body(16, weight: 700),
                    ),
                  ),
                  RoundButton(
                    icon: Icons.add_rounded,
                    label: 'One more',
                    color: Colors.transparent,
                    onPressed: () => setState(() => _quantity++),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.tomato,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(60),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  textStyle: AppText.display(18),
                ),
                onPressed: () {
                  store.add(_dish, option: _option, quantity: _quantity);
                  Navigator.of(context).pop();
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Add'),
                    Flexible(child: Text(total)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
