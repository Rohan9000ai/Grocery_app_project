import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';

// The three text boxes of ONE size row. The row owns its controllers,
// so the values survive while the form is on screen.
class VariantRowData {
  final Key key = UniqueKey(); // lets Flutter tell rows apart
  final TextEditingController label = TextEditingController(); // "500g"
  final TextEditingController price = TextEditingController();
  final TextEditingController stock = TextEditingController();

  void dispose() {
    label.dispose();
    price.dispose();
    stock.dispose();
  }
}

// One row of the size table: Size | Price | Stock | delete button.
class VariantFormRow extends StatelessWidget {
  final VariantRowData row;
  final String? Function(String?) labelValidator; // also checks for repeats
  final bool canRemove; // the last remaining row cannot be removed
  final VoidCallback onRemove;

  const VariantFormRow({
    super.key,
    required this.row,
    required this.labelValidator,
    required this.canRemove,
    required this.onRemove,
  });

  // The boxes are narrow on a phone, so the messages are short.
  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 14);

  String? _priceValidator(String? value) {
    final price = double.tryParse((value ?? '').trim());
    if (price == null || price <= 0) return 'Enter a price';
    if (price > 1000000) return 'Too high';
    return null;
  }

  String? _stockValidator(String? value) {
    final stock = int.tryParse((value ?? '').trim());
    if (stock == null) return 'Required';
    if (stock > 1000000) return 'Too high';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: row.label,
              validator: labelValidator,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Size',
                hintText: '500g',
                contentPadding: _padding,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: row.price,
              validator: _priceValidator,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Price (${AppConstants.currencySymbol})',
                contentPadding: _padding,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: row.stock,
              validator: _stockValidator,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Stock',
                contentPadding: _padding,
              ),
            ),
          ),
          IconButton(
            onPressed: canRemove ? onRemove : null,
            icon: const Icon(Icons.delete_outline),
            color: AppColors.accent,
            tooltip: 'Remove size',
          ),
        ],
      ),
    );
  }
}