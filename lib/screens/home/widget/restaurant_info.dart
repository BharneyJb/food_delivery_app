import 'package:flutter/material.dart';
import 'package:food_delivery_app/constants/colors.dart';

import '../../../models/restaurant.dart';

class RestaurantInfo extends StatelessWidget {
  final restaurant = Restaurant.generateRestaurant();

  RestaurantInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 40),
      padding: EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(5),
                        decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(5)),
                        child: Text(
                          restaurant.waitTime,
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        restaurant.distance,
                        style: TextStyle(
                            color: Colors.grey.withValues(alpha: 0.4),
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(restaurant.label,
                          style: TextStyle(
                              color: Colors.grey.withValues(alpha: 0.4),
                              fontSize: 16,
                              fontWeight: FontWeight.bold))
                    ],
                  )
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: Image.asset(
                  restaurant.logoUrl,
                  width: 80,
                ),
              )
            ],
          ),
          SizedBox(
            height: 5,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('"${restaurant.desc}"',
                  style: TextStyle(color: Colors.grey, fontSize: 16)),
              Row(
                children: [
                  Icon(
                    Icons.star_outline,
                    color: kPrimary,
                  ),
                  Text(
                    '${restaurant.score}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 15,)
                  
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}
