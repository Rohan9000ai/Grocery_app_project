import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../data/repositories/auth_repository.dart';

// Runs login / signup / password reset for the forms.
// The state is one bool: "isLoading" (true while a request is running),
// so the button shows a spinner and cannot be tapped twice.
class AuthFormNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  // Each method returns null on success, or a friendly error message.

  Future<String?> login({required String email, required String password}) {
    return _run(() => _repository.login(email: email, password: password));
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(
      () => _repository.signUp(name: name, email: email, password: password),
    );
  }

  Future<String?> sendPasswordReset(String email) {
    return _run(() => _repository.sendPasswordReset(email));
  }

  // Runs any action while showing the spinner, and turns errors into messages.
  Future<String?> _run(Future<void> Function() action) async {
    state = true;
    try {
      await action();
      return null;
    } catch (e) {
      return ErrorMapper.toMessage(e);
    } finally {
      state = false;
    }
  }
}

final authFormProvider =
    NotifierProvider<AuthFormNotifier, bool>(AuthFormNotifier.new);