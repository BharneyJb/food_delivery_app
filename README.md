<img src="web/icons/Icon-192.png" width="88" alt="">

# Munchwell

A food ordering app for a fictional restaurant, built with Flutter. Browse the menu, build an order, check out and watch it arrive.

**[Try it in your browser](https://bharneyjb.github.io/food_delivery_app/)**

| Home | Food detail | Cart | Checkout | Tracking |
| --- | --- | --- | --- | --- |
| ![Home screen with a burger banner and menu categories](docs/home.png) | ![Classic smash burger with portion choices](docs/detail.png) | ![Cart with three dishes and a total](docs/cart.png) | ![Checkout with address, time and payment](docs/checkout.png) | ![A rider on the way with the order](docs/tracking.png) |

## What it does

- **Menu:** 21 dishes in eight categories that you can tap or swipe between, under a banner that changes with the category and shrinks as you scroll.
- **Search:** finds dishes by name or ingredient as you type.
- **Favourites:** saved on the device, along with your address.
- **Food detail:** portion choices and quantity update the price, and the photo grows out of the dish you tapped.
- **Ordering:** cart, checkout with later delivery times, and an order you can follow to the door and order again.

It is a demo, so there is no backend. No payment is taken, and an order's whole journey plays in about a minute.

## How it is built

State lives in one `ChangeNotifier`, passed down with an `InheritedNotifier`, so there is no state management package to learn. The simulated delivery is a separate notifier, so its ten updates a second only rebuild the widgets that follow the order.

```
lib/
  data/      the menu
  models/    dishes, cart lines and orders
  state/     the store and the delivery simulation
  screens/   home, detail, search, favourites, cart, checkout, tracking
  widgets/   pieces shared between screens
  theme.dart colours, type and sizes
```

The tests run whole journeys, including a full order on a 320 px wide phone and with text at 1.6 times its normal size.

## Run it

You need Flutter 3.44 or newer.

```
flutter pub get
flutter run
flutter test
```

Every push to `main` is checked, and then published to the link above.

## Credits

The [Gabarito](https://github.com/naipefoundry/gabarito) and [Figtree](https://github.com/erikdkennedy/figtree) fonts are used under the SIL Open Font License.
