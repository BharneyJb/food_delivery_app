import 'cart_line.dart';

enum PaymentMethod {
  card('Card ending 4242', 'Expires 08/28'),
  cash('Cash', 'Pay the rider at the door');

  const PaymentMethod(this.label, this.detail);

  final String label;
  final String detail;
}

class Address {
  const Address(this.street, this.note);

  final String street;

  /// Helps the rider find the door. May be empty.
  final String note;
}

class Order {
  const Order({
    required this.lines,
    required this.totalCents,
    required this.address,
    required this.payment,
    required this.placedAt,
    required this.arrivesAt,
  });

  final List<CartLine> lines;
  final int totalCents;
  final Address address;
  final PaymentMethod payment;
  final DateTime placedAt;
  final DateTime arrivesAt;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
}

/// The time as the app writes it, such as 7:42 pm.
String formatTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'am' : 'pm'}';
}

/// The next two half-hour slots that leave time to cook and deliver.
List<DateTime> laterSlots(DateTime now) {
  final earliest = now.add(const Duration(minutes: 45));
  final hour = DateTime(
    earliest.year,
    earliest.month,
    earliest.day,
    earliest.hour,
  );
  final first = hour.add(Duration(minutes: earliest.minute < 30 ? 30 : 60));
  return [first, first.add(const Duration(minutes: 30))];
}
