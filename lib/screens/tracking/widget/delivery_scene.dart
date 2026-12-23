import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The street from the restaurant to the door, with the rider in between.
class DeliveryScene extends StatelessWidget {
  const DeliveryScene({super.key, required this.ride});

  /// How much of the ride is done, from 0 to 1.
  final double ride;

  // The street is drawn 390 wide, and the rider starts beside the restaurant.
  static const _size = Size(390, 250);
  static const _start = -48.0;
  static const _end = 42.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Tobi is ${(ride * 100).round()}% of the way to your home',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: SizedBox.fromSize(
            size: _size,
            child: Stack(
              children: [
                SvgPicture.asset('assets/scene/street.svg'),
                Transform.translate(
                  offset: Offset(_start + (_end - _start) * ride, 0),
                  child: SvgPicture.asset('assets/scene/rider.svg'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
