import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/utils/formatters.dart';

// A simple test that checks our formatting helpers.
void main() {
  test('price is shown in PKR with commas', () {
    expect(Formatters.price(1250), 'Rs 1,250');
  });

  test('weight is shown in g or kg', () {
    expect(Formatters.weight(500), '500g');
    expect(Formatters.weight(1000), '1kg');
    expect(Formatters.weight(1500), '1.5kg');
  });
}