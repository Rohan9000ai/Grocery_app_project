import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/utils/formatters.dart';
import 'package:grocery_app/data/models/variant_model.dart';
import 'package:grocery_app/data/repositories/product_repository.dart';

void main() {
  test('summary takes the lowest price and the total stock of active sizes', () {
    final summary = ProductRepository.summarize(const [
      VariantModel(id: '1', label: '200g', weightGrams: 200, price: 450, stock: 120),
      VariantModel(id: '2', label: '500g', weightGrams: 500, price: 800, stock: 85),
      VariantModel(id: '3', label: '800g', weightGrams: 800, price: 1100, stock: 42),
      // A switched-off size is ignored, even though it is the cheapest.
      VariantModel(id: '4', label: '100g', weightGrams: 100, price: 100, stock: 5, isActive: false),
    ]);

    expect(summary.minPrice, 450);
    expect(summary.totalStock, 247);
  });

  test('summary of no sizes is zero', () {
    final summary = ProductRepository.summarize(const []);
    expect(summary.minPrice, 0);
    expect(summary.totalStock, 0);
  });

  test('parseWeight reads grams and kilograms', () {
    expect(Formatters.parseWeight('500g'), 500);
    expect(Formatters.parseWeight('200 G'), 200);
    expect(Formatters.parseWeight('1kg'), 1000);
    expect(Formatters.parseWeight('1.5 kg'), 1500);
    expect(Formatters.parseWeight('2 pcs'), 0); // not a weight
    expect(Formatters.parseWeight(''), 0);
  });
}