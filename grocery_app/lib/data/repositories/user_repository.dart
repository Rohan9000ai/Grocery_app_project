import '../../core/constants/firestore_paths.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/functions_service.dart';

// Everything about the "users" collection.
class UserRepository {
  final FirestoreService _firestore;
  final FunctionsService _functions;

  UserRepository(this._firestore, this._functions);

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

  // ---------- Admin role (dev tool for now) ----------
  // The real work happens on the server in the setAdminRole function.
  // The server refuses the call unless the caller is already an admin.

  Future<void> promoteToAdmin(String email) => _setAdminRole(email, true);

  Future<void> removeAdmin(String email) => _setAdminRole(email, false);

  Future<void> _setAdminRole(String email, bool makeAdmin) async {
    await _functions.call('setAdminRole', {
      'email': email.trim(),
      'makeAdmin': makeAdmin,
    });
  }
}