import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../data/models/user_model.dart';
import '../../domain/auth_state.dart';

// Step 1: who is logged in? (just the uid, or null)
final authUidProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).uidChanges;
});

// Step 2: that user's profile document (live). It has the role.
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final uid = ref.watch(authUidProvider).valueOrNull;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).streamUser(uid);
});

// Step 3: combine both into one simple answer for the router and screens.
final authStateProvider = Provider<AuthState>((ref) {
  final uid = ref.watch(authUidProvider);
  final profile = ref.watch(userProfileProvider);

  // Still asking Firebase "is someone logged in?"
  if (uid.isLoading) return const AuthState.loading();

  // Nobody is logged in.
  if (uid.valueOrNull == null) return const AuthState.loggedOut();

  // Someone is logged in: wait for their profile.
  if (profile.isLoading) return const AuthState.loading();
  if (profile.hasError) return const AuthState.loggedOut();

  final user = profile.valueOrNull;
  // No profile yet: it is being created right now (signup), so keep waiting.
  if (user == null) return const AuthState.loading();

  return AuthState.fromUser(user);
});