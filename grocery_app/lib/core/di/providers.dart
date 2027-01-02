import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/firestore_service.dart';
import '../../data/services/functions_service.dart';
import '../../data/services/messaging_service.dart';
import '../../data/services/storage_service.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/services/image_upload_service.dart';
import '../../data/repositories/banner_repository.dart';
import '../../data/repositories/product_repository.dart';

// Global providers. Each object is created ONCE here, and every other file
// asks for it through Riverpod. Nobody calls FirebaseAuth.instance directly.

// ---------- Firebase instances ----------

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final firebaseStorageProvider =
    Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

final firebaseMessagingProvider =
    Provider<FirebaseMessaging>((ref) => FirebaseMessaging.instance);

final firebaseFunctionsProvider =
    Provider<FirebaseFunctions>((ref) => FirebaseFunctions.instance);

// ---------- Services (thin Firebase wrappers) ----------

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(firebaseAuthProvider)),
);

final firestoreServiceProvider = Provider<FirestoreService>(
  (ref) => FirestoreService(ref.watch(firestoreProvider)),
);

final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(ref.watch(firebaseStorageProvider)),
);

final messagingServiceProvider = Provider<MessagingService>(
  (ref) => MessagingService(
    ref.watch(firebaseMessagingProvider),
    ref.watch(firestoreServiceProvider),
  ),
);

final functionsServiceProvider = Provider<FunctionsService>(
  (ref) => FunctionsService(ref.watch(firebaseFunctionsProvider)),
);

// ---------- Repositories (what the rest of the app talks to) ----------

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(
    ref.watch(firestoreServiceProvider),
    ref.watch(functionsServiceProvider),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(authServiceProvider),
    ref.watch(userRepositoryProvider),
  ),
);

final imageUploadServiceProvider = Provider<ImageUploadService>(
  (ref) => ImageUploadService(),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(firestoreServiceProvider)),
);

final bannerRepositoryProvider = Provider<BannerRepository>(
  (ref) => BannerRepository(ref.watch(firestoreServiceProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(firestoreServiceProvider)),
);