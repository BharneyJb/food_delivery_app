import 'package:flutter/material.dart';

import '../theme.dart';

/// A dish photo that grows into the detail screen when [heroTag] matches.
class DishPhoto extends StatelessWidget {
  const DishPhoto({
    super.key,
    required this.asset,
    required this.heroTag,
    this.radius = AppSizes.photoRadius,
    this.alignment = Alignment.center,
    this.label,
  });

  final String asset;
  final String heroTag;
  final double radius;
  final Alignment alignment;

  /// Describes the photo. Leave out where the dish name is right beside it.
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      flightShuttleBuilder: (_, animation, direction, from, to) {
        final fromPhoto = (from.widget as Hero).child as _Photo;
        final toPhoto = (to.widget as Hero).child as _Photo;
        final pushing = direction == HeroFlightDirection.push;
        // The animation runs backwards on the way out.
        final small = pushing ? fromPhoto : toPhoto;
        final large = pushing ? toPhoto : fromPhoto;
        return AnimatedBuilder(
          animation: animation,
          builder: (_, _) => Stack(
            fit: StackFit.expand,
            children: [
              // A banner and a detail screen can show the dish differently.
              for (final photo in {small.asset, large.asset})
                Opacity(
                  opacity: photo == small.asset ? 1 : animation.value,
                  child: _Photo(
                    asset: photo,
                    radius: Tween(
                      begin: small.radius,
                      end: large.radius,
                    ).transform(animation.value),
                    alignment: large.alignment,
                  ),
                ),
              // The detail sheet's top edge, so it doesn't pop in on landing.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: AppSizes.sheetRadius * animation.value,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppSizes.sheetRadius),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: _Photo(
        asset: asset,
        radius: radius,
        alignment: alignment,
        label: label,
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.asset,
    required this.radius,
    required this.alignment,
    this.label,
  });

  final String asset;
  final double radius;
  final Alignment alignment;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        alignment: alignment,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: label,
        excludeFromSemantics: label == null,
      ),
    );
  }
}
