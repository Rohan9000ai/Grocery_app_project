import 'package:firebase_messaging/firebase_messaging.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/utils/logger.dart';
import 'firestore_service.dart';

// Handles push notification permission and the phone's FCM token.
// STUB: it is not connected to any screen yet. We use it after login (later).
class MessagingService {
  final FirebaseMessaging _messaging;
  final FirestoreService _firestore;

  MessagingService(this._messaging, this._firestore);

  // Asks the user: "Allow notifications?"
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // The token is this phone's address for push messages.
  Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      // Can fail on web or without permission. The app keeps working.
      Logger.error('Could not get FCM token', e);
      return null;
    }
  }

  // Saves the token in users/{uid}, so the server can notify this user.
  Future<void> saveToken(String uid) async {
    final token = await getToken();
    if (token == null) return;
    await _firestore.setDoc(
      '${FirestorePaths.users}/$uid',
      {'fcmToken': token},
      merge: true,
    );
  }

  // Tokens can change. Save the new one whenever that happens.
  void listenToTokenRefresh(String uid) {
    _messaging.onTokenRefresh.listen((token) {
      _firestore.setDoc(
        '${FirestorePaths.users}/$uid',
        {'fcmToken': token},
        merge: true,
      );
    });
  }
}