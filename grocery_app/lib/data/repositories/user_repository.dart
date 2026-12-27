import '../../core/constants/firestore_paths.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

// Everything about the "users" collection.
class UserRepository {
  final FirestoreService _firestore;

  UserRepository(this._firestore);

  // users/{uid}
  String _docPath(String uid) => '${FirestorePaths.users}/$uid';

  Future<void> createUser(UserModel user) {
    return _firestore.setDoc(_docPath(user.id), user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final map = await _firestore.getDoc(_docPath(uid));
    return map == null ? null : UserModel.fromMap(map);
  }

  // Live updates: if the role changes in the database, the app notices.
  Stream<UserModel?> streamUser(String uid) {
    return _firestore
        .streamDoc(_docPath(uid))
        .map((map) => map == null ? null : UserModel.fromMap(map));
  }

  // Safety net: creates the profile only if it does not exist yet.
  Future<void> createIfMissing({
    required String uid,
    required String name,
    required String email,
  }) async {
    final existing = await getUser(uid);
    if (existing != null) return;

    await createUser(
      UserModel(id: uid, name: name, email: email, createdAt: DateTime.now()),
    );
  }
}