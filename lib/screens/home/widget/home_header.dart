import 'package:flutter/material.dart';

import '../../../data/menu.dart';
import '../../../models/dish.dart';
import '../../../theme.dart';
import '../../../widgets/dish_photo.dart';
import '../../../widgets/fact.dart';
import '../../../widgets/round_button.dart';
import '../../detail/detail.dart';
import '../../favourites/favourites.dart';
import '../../search/search.dart';

/// The coral banner. It shrinks to a slim bar as the menu scrolls.
class HomeHeader extends SliverPersistentHeaderDelegate {
  const HomeHeader({required this.topInset, required this.street});

  final double topInset;
  final String street;

  static const _heroTag = 'banner-classic-smash';

  @override
  double get minExtent => topInset + 64;

  @override
  double get maxExtent => topInset + 380;

  @override
  bool shouldRebuild(HomeHeader oldDelegate) =>
      topInset != oldDelegate.topInset || street != oldDelegate.street;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final collapse = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    // The banner's contents are gone before the slim bar's title appears.
    final banner = (1 - collapse * 1.6).clamp(0.0, 1.0);
    final title = ((collapse - .75) * 4).clamp(0.0, 1.0);
    final featured = dishById('classic-smash');
    void openFeatured() =>
        Navigator.of(context).push(detailRoute(featured, _heroTag));

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(AppSizes.sheetRadius * (1 - collapse)),
      ),
      child: Material(
        color: AppColors.coral,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                ignoring: banner < .5,
                child: Opacity(
                  opacity: banner,
                  child: _banner(featured, openFeatured),
                ),
              ),
            ),
            Positioned(
              left: AppSizes.margin,
              right: AppSizes.margin,
              top: topInset + 10,
              child: _toolbar(context, title),
            ),
          ],
        ),
      ),
    );
  }

  Widget _banner(Dish featured, VoidCallback openFeatured) {
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 272,
          child: GestureDetector(
            onTap: openFeatured,
            excludeFromSemantics: true,
            child: DishPhoto(
              asset: featured.widePhoto!,
              heroTag: _heroTag,
              radius: AppSizes.sheetRadius,
            ),
          ),
        ),
        Positioned(
          left: AppSizes.margin,
          right: AppSizes.margin,
          top: topInset + 64,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                child: Text(
                  'Munchwell',
                  style: AppText.display(50, weight: 800, height: .94),
                ),
              ),
              const SizedBox(height: 12),
              FittedBox(
                child: Row(
                  children: [
                    const Fact('20–30 min', icon: Icons.schedule_rounded),
                    const SizedBox(width: 14),
                    const Fact('4.8', icon: Icons.star_rounded),
                    const SizedBox(width: 14),
                    Fact('${formatPrice(deliveryCents)} delivery'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: AppSizes.margin,
          bottom: AppSizes.margin,
          child: _FeaturedButton(dish: featured, onPressed: openFeatured),
        ),
      ],
    );
  }

  Widget _toolbar(BuildContext context, double title) {
    void open(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    return Row(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Opacity(
                opacity: 1 - title,
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 21,
                      color: AppColors.ink,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        street,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(15, weight: 600),
                      ),
                    ),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Opacity(
                  opacity: title,
                  child: Text(
                    'Munchwell',
                    maxLines: 1,
                    style: AppText.display(26, weight: 800),
                  ),
                ),
              ),
            ],
          ),
        ),
        RoundButton(
          icon: Icons.favorite_border_rounded,
          label: 'Favourites',
          onPressed: () => open(const FavouritesScreen()),
        ),
        const SizedBox(width: 8),
        RoundButton(
          icon: Icons.search_rounded,
          label: 'Search the menu',
          onPressed: () => open(const SearchScreen()),
        ),
      ],
    );
  }
}

class _FeaturedButton extends StatelessWidget {
  const _FeaturedButton({required this.dish, required this.onPressed});

  final Dish dish;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.butter,
        foregroundColor: AppColors.ink,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.fromLTRB(18, 7, 8, 7),
        textStyle: AppText.display(17),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${dish.name} ${formatPrice(dish.priceCents)}'),
          const SizedBox(width: 10),
          const CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.ink,
            child: Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
