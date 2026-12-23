import 'package:flutter/material.dart';

import '../../data/menu.dart';
import '../../models/dish.dart';
import '../../models/order.dart';
import '../../state/app_store.dart';
import '../../theme.dart';
import '../../widgets/main_button.dart';
import '../../widgets/pill.dart';
import '../../widgets/screen_title.dart';
import '../../widgets/totals_panel.dart';
import '../tracking/tracking.dart';
import 'widget/address_sheet.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<DateTime>? _slots;

  /// Null means as soon as possible.
  DateTime? _slot;
  var _payment = PaymentMethod.card;

  void _placeOrder(AppStore store) {
    final tracker = store.placeOrder(payment: _payment, slot: _slot);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => TrackingScreen(tracker: tracker)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    // Worked out once, so the choices don't move while someone is choosing.
    final slots = _slots ??= laterSlots(store.now());
    final count = store.cartCount;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ScreenTitle('Checkout'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  const _Heading('Deliver to'),
                  _AddressCard(address: store.address),
                  const SizedBox(height: 24),
                  const _Heading('When'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Pill(
                        label: 'In 20–30 min',
                        selected: _slot == null,
                        onPressed: () => setState(() => _slot = null),
                      ),
                      for (final slot in slots)
                        Pill(
                          label: formatTime(slot),
                          selected: _slot == slot,
                          onPressed: () => setState(() => _slot = slot),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _Heading('Pay with'),
                  for (final method in PaymentMethod.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PaymentOption(
                        method: method,
                        selected: method == _payment,
                        onPressed: () => setState(() => _payment = method),
                      ),
                    ),
                ],
              ),
            ),
            TotalsPanel(
              rows: [
                (count == 1 ? '1 item' : '$count items', store.cartCents),
                ('Delivery', deliveryCents),
              ],
              action: MainButton(
                label: 'Place order',
                amount: formatPrice(store.totalCents),
                onPressed: count == 0 ? null : () => _placeOrder(store),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: AppText.display(20)),
  );
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address});

  final Address address;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.coral,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showAddressSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(Icons.home_outlined, size: 28, color: AppColors.ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(address.street, style: AppText.display(19)),
                    if (address.note.isNotEmpty)
                      Text(address.note, style: AppText.body(15)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Edit',
                style: AppText.body(
                  15,
                  weight: 700,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onPressed,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size.fromHeight(68),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          side: BorderSide(
            width: 2,
            color: selected ? AppColors.ink : AppColors.line,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          children: [
            Icon(
              method == PaymentMethod.card
                  ? Icons.credit_card_rounded
                  : Icons.payments_outlined,
              size: 24,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method.label, style: AppText.body(16, weight: 600)),
                  Text(
                    method.detail,
                    style: AppText.body(14, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_circle_rounded, size: 28),
          ],
        ),
      ),
    );
  }
}
