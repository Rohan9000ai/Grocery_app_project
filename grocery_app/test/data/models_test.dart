import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/constants/order_status.dart';
import 'package:grocery_app/data/models/address_model.dart';
import 'package:grocery_app/data/models/cart_item_model.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_item_model.dart';
import 'package:grocery_app/data/models/order_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/models/status_history_model.dart';

// Roundtrip test: model -> toMap -> fromMap -> same values.
void main() {
  final date = DateTime(2026, 12, 10, 10, 42);

  test('ProductModel survives toMap and fromMap', () {
    final product = ProductModel(
      id: 'p1',
      name: 'Sweet strawberries',
      description: 'Sun-ripened and sweet.',
      categoryId: 'c1',
      sku: 'FRU-STR-001',
      images: ['a.jpg', 'b.jpg'],
      tags: ['fruit'],
      isActive: true,
      minPrice: 450,
      totalStock: 247,
      createdAt: date,
    );

    final map = product.toMap();
    expect(map['nameLower'], 'sweet strawberries'); // saved for search

    map['id'] = 'p1'; // FirestoreService adds the id when reading
    final copy = ProductModel.fromMap(map);

    expect(copy.id, 'p1');
    expect(copy.name, 'Sweet strawberries');
    expect(copy.categoryId, 'c1');
    expect(copy.images, ['a.jpg', 'b.jpg']);
    expect(copy.minPrice, 450);
    expect(copy.totalStock, 247);
    expect(copy.createdAt, date);
  });

  test('OrderModel survives toMap and fromMap', () {
    final order = OrderModel(
      id: 'abc',
      orderId: 'ORD-20261210-0001',
      userId: 'u1',
      userName: 'Julia',
      phone: '03001234567',
      items: const [
        OrderItemModel(
          productId: 'p1',
          name: 'Strawberries',
          variantLabel: '500g',
          qty: 2,
          unitPrice: 450,
          lineTotal: 900,
        ),
      ],
      subtotal: 900,
      deliveryFee: 150,
      grandTotal: 1050,
      address: const AddressModel(
        id: 'a1',
        label: 'Home',
        fullName: 'Julia',
        line1: '42 Maple Avenue',
        city: 'Lahore',
        phone: '03001234567',
      ),
      status: OrderStatus.packed,
      statusHistory: [
        StatusHistoryModel(status: OrderStatus.placed, at: date, by: 'u1'),
        StatusHistoryModel(status: OrderStatus.packed, at: date, by: 'admin'),
      ],
      createdAt: date,
      updatedAt: date,
    );

    final map = order.toMap();
    map['id'] = 'abc';
    final copy = OrderModel.fromMap(map);

    expect(copy.orderId, 'ORD-20261210-0001');
    expect(copy.status, OrderStatus.packed);
    expect(copy.items.length, 1);
    expect(copy.items.first.lineTotal, 900);
    expect(copy.address.city, 'Lahore');
    expect(copy.statusHistory.length, 2);
    expect(copy.grandTotal, 1050);
    expect(copy.totalItems, 2);
  });

  test('CartModel calculates subtotal and item count', () {
    const cart = CartModel(
      items: [
        CartItemModel(
          productId: 'p1',
          variantId: 'v1',
          name: 'Strawberries',
          variantLabel: '500g',
          qty: 2,
          priceAtAdd: 450,
        ),
        CartItemModel(
          productId: 'p2',
          variantId: 'v2',
          name: 'Avocado',
          variantLabel: '2 pcs',
          qty: 1,
          priceAtAdd: 320,
        ),
      ],
    );

    expect(cart.subtotal, 1220); // 2 x 450 + 1 x 320
    expect(cart.totalItems, 3);
    expect(cart.isEmpty, false);
  });

  test('OrderStatus cancel rule', () {
    expect(OrderStatus.placed.canCancel, true);
    expect(OrderStatus.packed.canCancel, false);
    expect(OrderStatus.fromValue('out_for_delivery'), OrderStatus.outForDelivery);
  });
}