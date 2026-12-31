import '../../core/constants/firestore_paths.dart';
import '../models/banner_model.dart';
import '../services/firestore_service.dart';

// Everything about the "banners" collection (the home screen slides).
class BannerRepository {
  final FirestoreService _firestore;

  BannerRepository(this._firestore);

  String _docPath(String id) => '${FirestorePaths.banners}/$id';

  List<BannerModel> _toList(List<Map<String, dynamic>> maps) {
    return maps.map(BannerModel.fromMap).toList();
  }

  // For the admin: every banner (also switched-off ones), in slide order.
  Stream<List<BannerModel>> streamAll() {
    return _firestore
        .streamCollection(
          FirestorePaths.banners,
          query: (q) => q.orderBy('displayOrder'),
        )
        .map(_toList);
  }

  // For customers: only banners that are switched on AND inside their dates.
  // The number of slides on the home screen is simply the length of this list.
  // We filter and sort here, so no Firestore index is needed.
  Stream<List<BannerModel>> streamLive() {
    return _firestore
        .streamCollection(
          FirestorePaths.banners,
          query: (q) => q.where('isActive', isEqualTo: true),
        )
        .map((maps) {
      final list = _toList(maps).where((banner) => banner.isLive).toList();
      list.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return list;
    });
  }

  // Returns the new document id.
  Future<String> addBanner(BannerModel banner) {
    return _firestore.addDoc(FirestorePaths.banners, banner.toMap());
  }

  Future<void> updateBanner(BannerModel banner) {
    return _firestore.updateDoc(_docPath(banner.id), banner.toMap());
  }

  // The on/off switch in the list.
  Future<void> setActive(String id, bool isActive) {
    return _firestore.updateDoc(_docPath(id), {'isActive': isActive});
  }

  // Saves a new slide order. The list is in the NEW order, so the first
  // banner gets displayOrder 1, the second 2, and so on.
  // Only banners whose number changed are written, all in one batch.
  Future<void> saveOrder(List<BannerModel> inOrder) async {
    final updates = <String, Map<String, dynamic>>{};
    for (var i = 0; i < inOrder.length; i++) {
      final newOrder = i + 1;
      if (inOrder[i].displayOrder != newOrder) {
        updates[_docPath(inOrder[i].id)] = {'displayOrder': newOrder};
      }
    }
    if (updates.isEmpty) return;
    await _firestore.updateMany(updates);
  }

  Future<void> deleteBanner(String id) {
    return _firestore.deleteDoc(_docPath(id));
  }
}