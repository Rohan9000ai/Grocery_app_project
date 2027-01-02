import 'package:cloud_firestore/cloud_firestore.dart';

// A shortcut type: a function that adds filters to a query.
// Example: (q) => q.where('isActive', isEqualTo: true).limit(10)
typedef QueryBuilder = Query<Map<String, dynamic>> Function(
  Query<Map<String, dynamic>> query,
);

// Thin wrapper around Cloud Firestore.
// Every result is a plain Map with the document id added under 'id'.
class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService(this._db);

  // ---------- Read one document ----------

  Future<Map<String, dynamic>?> getDoc(String path) async {
    final doc = await _db.doc(path).get();
    return _toMap(doc);
  }

  Stream<Map<String, dynamic>?> streamDoc(String path) {
    return _db.doc(path).snapshots().map(_toMap);
  }

  // ---------- Read many documents ----------

  Future<List<Map<String, dynamic>>> getCollection(
    String path, {
    QueryBuilder? query,
  }) async {
    final snapshot = await _buildQuery(path, query).get();
    return snapshot.docs.map(_docToMap).toList();
  }

  // Live updates: the list refreshes by itself when data changes.
  Stream<List<Map<String, dynamic>>> streamCollection(
    String path, {
    QueryBuilder? query,
  }) {
    return _buildQuery(path, query)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_docToMap).toList());
  }

  // ---------- Write ----------

  // Creates a document with an automatic id and returns that id.
  Future<String> addDoc(String collectionPath, Map<String, dynamic> data) async {
    final ref = await _db.collection(collectionPath).add(data);
    return ref.id;
  }

  // Creates or replaces a document. merge: true keeps the other fields.
  Future<void> setDoc(
    String path,
    Map<String, dynamic> data, {
    bool merge = false,
  }) {
    return _db.doc(path).set(data, SetOptions(merge: merge));
  }

  // Changes only the given fields (the document must already exist).
  Future<void> updateDoc(String path, Map<String, dynamic> data) {
    return _db.doc(path).update(data);
  }

  Future<void> deleteDoc(String path) {
    return _db.doc(path).delete();
  }
  // Changes several documents in ONE step: they all change, or none does.
  // updates = {documentPath: {field: newValue}}
  Future<void> updateMany(Map<String, Map<String, dynamic>> updates) {
    final batch = _db.batch();
    updates.forEach((path, data) => batch.update(_db.doc(path), data));
    return batch.commit();
  }
  // Saves several writes in ONE step: they all succeed, or none does.
  // Example:
  //   await firestore.runBatch((batch) {
  //     batch.set('products/p1', {...});
  //     batch.addToNumber('categories/c1', 'productCount', 1);
  //   });
  Future<void> runBatch(void Function(BatchBuilder batch) build) {
    final builder = BatchBuilder(_db);
    build(builder);
    return builder.commit();
  }
  // Makes a new document id without saving anything yet.
  // Useful when we need the id first (for example to name an image).
  String newId(String collectionPath) {
    return _db.collection(collectionPath).doc().id;
  }

  // ---------- Private helpers ----------

  Query<Map<String, dynamic>> _buildQuery(String path, QueryBuilder? query) {
    final Query<Map<String, dynamic>> base = _db.collection(path);
    return query == null ? base : query(base);
  }

  Map<String, dynamic>? _toMap(DocumentSnapshot<Map<String, dynamic>> doc) {
    if (!doc.exists) return null;
    return {...doc.data()!, 'id': doc.id};
  }

  Map<String, dynamic> _docToMap(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return {...doc.data(), 'id': doc.id};
  }
}
// Collects writes so they can be saved together (see FirestoreService.runBatch).
class BatchBuilder {
  final FirebaseFirestore _db;
  final WriteBatch _batch;

  BatchBuilder(this._db) : _batch = _db.batch();

  void set(String path, Map<String, dynamic> data) {
    _batch.set(_db.doc(path), data);
  }

  void update(String path, Map<String, dynamic> data) {
    _batch.update(_db.doc(path), data);
  }

  void delete(String path) {
    _batch.delete(_db.doc(path));
  }

  // Adds to (or subtracts from) a number without reading it first.
  void addToNumber(String path, String field, int by) {
    _batch.update(_db.doc(path), {field: FieldValue.increment(by)});
  }

  Future<void> commit() => _batch.commit();
}