import 'package:flutter/material.dart';

import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../data/models/variant_model.dart';
import 'variant_form_row.dart';

// Holds the rows of the size table. The form creates ONE of these,
// shows it with VariantListEditor, and reads the result when saving.
class VariantListController extends ChangeNotifier {
  static const int maxRows = 8;

  final List<VariantRowData> rows = [];

  // A new form starts with one empty row.
  VariantListController() {
    addRow();
  }

  void addRow() {
    if (rows.length >= maxRows) return;
    final row = VariantRowData();
    // Typing a stock number changes the summary line, so tell the screen.
    row.stock.addListener(notifyListeners);
    rows.add(row);
    notifyListeners();
  }

  void removeRow(VariantRowData row) {
    if (rows.length <= 1) return; // keep at least one size
    rows.remove(row);
    notifyListeners();
    // Dispose after the screen has rebuilt without this row.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  int get totalStock {
    return rows.fold<int>(
      0,
      (total, row) => total + (int.tryParse(row.stock.text.trim()) ?? 0),
    );
  }

  // Checks the "Size" text of one row. Two rows cannot have the same size.
  String? validateLabel(VariantRowData row, String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Required';
    if (text.length > 20) return 'Too long';

    final repeated = rows.any(
      (other) =>
          other != row && other.label.text.trim().toLowerCase() == text.toLowerCase(),
    );
    return repeated ? 'Repeated' : null;
  }

  // Turns the rows into variants. Call it only after the form is valid.
  List<VariantModel> toVariants() {
    return rows.map((row) {
      final label = row.label.text.trim();
      return VariantModel(
        id: '', // new variants get their id when saved
        label: label,
        weightGrams: Formatters.parseWeight(label),
        price: double.parse(row.price.text.trim()),
        stock: int.parse(row.stock.text.trim()),
      );
    }).toList();
  }

  @override
  void dispose() {
    for (final row in rows) {
      row.dispose();
    }
    super.dispose();
  }
}

// The size table: one row per size, an "Add size" button and a summary line.
class VariantListEditor extends StatelessWidget {
  final VariantListController controller;

  const VariantListEditor({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder rebuilds this part whenever the controller changes.
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final rows = controller.rows;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final row in rows)
              VariantFormRow(
                key: row.key,
                row: row,
                canRemove: rows.length > 1,
                labelValidator: (value) => controller.validateLabel(row, value),
                onRemove: () => controller.removeRow(row),
              ),
            TextButton.icon(
              onPressed: rows.length >= VariantListController.maxRows
                  ? null
                  : controller.addRow,
              icon: const Icon(Icons.add),
              label: const Text('Add size'),
            ),
            const SizedBox(height: 4),
            Text(
              '${rows.length} ${rows.length == 1 ? 'size' : 'sizes'} · '
              '${controller.totalStock} units in stock',
              style: AppTextStyles.bodyMuted,
            ),
          ],
        );
      },
    );
  }
}