import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/utils/extensions.dart';
import 'package:grocery_app/data/models/category_model.dart';

void main() {
  test('CategoryModel survives toMap and fromMap', () {
    const category = CategoryModel(
      id: 'c1',
      name: 'Fresh fruits',
      slug: 'fresh-fruits',
      description: 'Naturally sweet.',
      mainImageUrl: 'https://example.com/fruits.jpg',
      displayOrder: 2,
      isActive: false,
      productCount: 5,
    );

    final map = category.toMap();
    // The server-owned fields are not written by toMap.
    expect(map.containsKey('productCount'), false);
    expect(map.containsKey('id'), false);

    // FirestoreService adds the id, and the database holds the count.
    map['id'] = 'c1';
    map['productCount'] = 5;
    final copy = CategoryModel.fromMap(map);

    expect(copy.name, 'Fresh fruits');
    expect(copy.mainImageUrl, 'https://example.com/fruits.jpg');
    expect(copy.displayOrder, 2);
    expect(copy.isActive, false);
    expect(copy.productCount, 5);
  });

  test('slug makes a url-friendly name', () {
    expect('Fresh fruits'.slug, 'fresh-fruits');
    expect('Dairy & eggs'.slug, 'dairy-eggs');
    expect('  Citrus & more!  '.slug, 'citrus-more');
  });
}