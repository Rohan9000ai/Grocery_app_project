import '../../core/constants/firestore_paths.dart';
import '../../core/errors/app_exception.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

// Everything about the "categories" collection.
class CategoryRepository {
  final FirestoreService _firestore;

  CategoryRepository(this._firestore);

  String _docPath(String id) => '${FirestorePaths.categories}/$id';

  List<CategoryModel> _toList(List<Map<String, dynamic>> maps) {
    return maps.map(CategoryModel.fromMap).toList();
  }

  // For the admin: every category (also hidden ones), in display order.
  Stream<List<CategoryModel>> streamAll() {
    return _firestore
        .streamCollection(
          FirestorePaths.categories,
          query: (q) => q.orderBy('displayOrder'),
        )
        .map(_toList);
  }

  // For customers: only visible categories.
  // We sort here instead of in the query, so no Firestore index is needed.
  Stream<List<CategoryModel>> streamActive() {
    return _firestore
        .streamCollection(
          FirestorePaths.categories,
          query: (q) => q.where('isActive', isEqualTo: true),
        )
        .map((maps) {
      final list = _toList(maps);
      list.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return list;
    });
  }

  // Returns the new document id.
  Future<String> addCategory(CategoryModel category) {
    final data = category.toMap();
    data['productCount'] = 0; // toMap leaves it out, a new category has none
    return _firestore.addDoc(FirestorePaths.categories, data);
  }

  // Changes only the fields in toMap(), so productCount is never overwritten.
  Future<void> updateCategory(CategoryModel category) {
    return _firestore.updateDoc(_docPath(category.id), category.toMap());
  }

  // A category that still has products cannot be deleted,
  // otherwise those products would point to a category that is gone.
  Future<void> deleteCategory(String id) async {
    final products = await _firestore.getCollection(
      FirestorePaths.products,
      query: (q) => q.where('categoryId', isEqualTo: id).limit(1),
    );
    if (products.isNotEmpty) {
      throw const AppException(
        'This category still has products. Move or delete them first.',
      );
    }
    await _firestore.deleteDoc(_docPath(id));
  }
}