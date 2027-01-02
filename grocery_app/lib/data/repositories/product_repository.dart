import '../../core/constants/firestore_paths.dart';
import '../models/product_model.dart';
import '../models/variant_model.dart';
import '../services/firestore_service.dart';

// The two totals we copy onto a product, worked out from its variants.
class VariantSummary {
  final double minPrice; // the "From Rs 150" price
  final int totalStock; // all sizes together

  const VariantSummary(this.minPrice, this.totalStock);
}

// Everything about the "products" collection and its "variants" sub-collection.
// A product and its variants are always saved together in one batch,
// so we never get a product without sizes (or the other way round).
class ProductRepository {
  final FirestoreService _firestore;

  ProductRepository(this._firestore);

  String _productPath(String id) => '${FirestorePaths.products}/$id';

  String _variantsPath(String productId) =>
      '${_productPath(productId)}/${FirestorePaths.variants}';

  String _reviewsPath(String productId) =>
      '${_productPath(productId)}/${FirestorePaths.reviews}';

  String _categoryPath(String id) => '${FirestorePaths.categories}/$id';

  // ---------- Read ----------

  // For the admin list (Day 9): newest first.
  Stream<List<ProductModel>> streamAll() {
    return _firestore
        .streamCollection(
          FirestorePaths.products,
          query: (q) => q.orderBy('createdAt', descending: true),
        )
        .map((maps) => maps.map(ProductModel.fromMap).toList());
  }

  // The sizes of one product, smallest first (200g, 500g, 800g).
  // Sorted here, so no Firestore index is needed.
  Stream<List<VariantModel>> streamVariants(String productId) {
    return _firestore
        .streamCollection(_variantsPath(productId))
        .map((maps) => _sortedVariants(maps));
  }

  Future<List<VariantModel>> getVariants(String productId) async {
    final maps = await _firestore.getCollection(_variantsPath(productId));
    return _sortedVariants(maps);
  }

  List<VariantModel> _sortedVariants(List<Map<String, dynamic>> maps) {
    final list = maps.map(VariantModel.fromMap).toList();
    list.sort((a, b) => a.weightGrams.compareTo(b.weightGrams));
    return list;
  }

  // ---------- Create ----------

  // Saves the product, all its variants, and the category counter together.
  // Returns the new product id.
  Future<String> createProduct(
    ProductModel product,
    List<VariantModel> variants,
  ) async {
    final id = _firestore.newId(FirestorePaths.products);
    final variantsPath = _variantsPath(id);

    await _firestore.runBatch((batch) {
      batch.set(_productPath(id), _productData(product, variants));
      for (final variant in variants) {
        batch.set('$variantsPath/${_firestore.newId(variantsPath)}', variant.toMap());
      }
      _adjustCounts(batch, after: product);
    });

    return id;
  }

  // ---------- Update (used from Day 9) ----------

  // before = the product as it was, after = the product as edited.
  // variants = the full list after editing. A variant with an id is updated,
  // one without an id is new, and saved variants missing from the list are deleted.
  Future<void> updateProduct({
    required ProductModel before,
    required ProductModel after,
    required List<VariantModel> variants,
  }) async {
    final variantsPath = _variantsPath(after.id);
    final oldMaps = await _firestore.getCollection(variantsPath);
    final oldIds = oldMaps.map((m) => m['id'] as String).toSet();

    await _firestore.runBatch((batch) {
      batch.update(_productPath(after.id), _productData(after, variants));

      final keptIds = <String>{};
      for (final variant in variants) {
        if (variant.id.isNotEmpty && oldIds.contains(variant.id)) {
          batch.update('$variantsPath/${variant.id}', variant.toMap());
          keptIds.add(variant.id);
        } else {
          batch.set('$variantsPath/${_firestore.newId(variantsPath)}', variant.toMap());
        }
      }

      // Sizes the admin removed from the form.
      for (final id in oldIds.difference(keptIds)) {
        batch.delete('$variantsPath/$id');
      }

      _adjustCounts(batch, before: before, after: after);
    });
  }

  // ---------- Delete (used from Day 9) ----------

  // Removes the product, its sizes and its reviews.
  Future<void> deleteProduct(ProductModel product) async {
    final variantMaps = await _firestore.getCollection(_variantsPath(product.id));
    final reviewMaps = await _firestore.getCollection(_reviewsPath(product.id));

    await _firestore.runBatch((batch) {
      for (final map in variantMaps) {
        batch.delete('${_variantsPath(product.id)}/${map['id']}');
      }
      for (final map in reviewMaps) {
        batch.delete('${_reviewsPath(product.id)}/${map['id']}');
      }
      batch.delete(_productPath(product.id));
      _adjustCounts(batch, before: product);
    });
  }

  // ---------- Helpers ----------

  // Minimum price and total stock of the active sizes.
  // Public and static so it can be tested without a database.
  static VariantSummary summarize(List<VariantModel> variants) {
    final active = variants.where((v) => v.isActive).toList();
    if (active.isEmpty) return const VariantSummary(0, 0);

    var minPrice = active.first.price;
    var totalStock = 0;
    for (final variant in active) {
      if (variant.price < minPrice) minPrice = variant.price;
      totalStock += variant.stock;
    }
    return VariantSummary(minPrice, totalStock);
  }

  // The product's own data, plus the two totals copied from its variants.
  // This way the totals can never be forgotten or wrong.
  Map<String, dynamic> _productData(
    ProductModel product,
    List<VariantModel> variants,
  ) {
    final summary = summarize(variants);
    final data = product.toMap();
    data['minPrice'] = summary.minPrice;
    data['totalStock'] = summary.totalStock;
    return data;
  }

  // productCount of a category = its PUBLISHED products.
  // Leaving a category (or being unpublished) subtracts one,
  // joining one (or being published) adds one.
  void _adjustCounts(
    BatchBuilder batch, {
    ProductModel? before,
    ProductModel? after,
  }) {
    if (before != null && before.isActive) {
      batch.addToNumber(_categoryPath(before.categoryId), 'productCount', -1);
    }
    if (after != null && after.isActive) {
      batch.addToNumber(_categoryPath(after.categoryId), 'productCount', 1);
    }
  }
}