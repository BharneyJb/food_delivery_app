import 'package:flutter/material.dart';

import '../../../models/order.dart';
import '../../../state/app_store.dart';
import '../../../theme.dart';
import '../../../widgets/main_button.dart';

Future<void> showAddressSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.sheetRadius),
        ),
      ),
      builder: (_) => const _AddressSheet(),
    );

class _AddressSheet extends StatefulWidget {
  const _AddressSheet();

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _form = GlobalKey<FormState>();
  TextEditingController? _street;
  TextEditingController? _note;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final address = StoreScope.of(context).address;
    _street ??= TextEditingController(text: address.street);
    _note ??= TextEditingController(text: address.note);
  }

  @override
  void dispose() {
    _street?.dispose();
    _note?.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    StoreScope.of(context).address = Address(
      _street!.text.trim(),
      _note!.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        28,
        20,
        20 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Deliver to', style: AppText.display(26, weight: 700)),
            const SizedBox(height: 18),
            _field(
              label: 'Street address',
              controller: _street!,
              action: TextInputAction.next,
              hints: const [AutofillHints.streetAddressLine1],
              validator: (value) =>
                  value!.trim().isEmpty ? 'Enter the street and number' : null,
            ),
            const SizedBox(height: 14),
            _field(
              label: 'Note for the rider (optional)',
              controller: _note!,
              action: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 22),
            MainButton(label: 'Save address', onPressed: _save),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required TextInputAction action,
    List<String>? hints,
    FormFieldValidator<String>? validator,
    ValueChanged<String>? onSubmitted,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: color, width: 2),
    );
    return TextFormField(
      controller: controller,
      textInputAction: action,
      textCapitalization: TextCapitalization.sentences,
      autofillHints: hints,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      style: AppText.body(16),
      cursorColor: AppColors.tomato,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppText.body(16, color: AppColors.muted),
        errorStyle: AppText.body(14, color: AppColors.tomato),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        enabledBorder: border(AppColors.line),
        focusedBorder: border(AppColors.ink),
        errorBorder: border(AppColors.tomato),
        focusedErrorBorder: border(AppColors.tomato),
      ),
    );
  }
}
