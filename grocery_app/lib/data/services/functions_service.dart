import 'package:cloud_functions/cloud_functions.dart';

import '../../core/errors/app_exception.dart';

// Calls our Cloud Functions (server code) from the app.
// STUB: we will use it for setAdminRole and others when the functions exist.
class FunctionsService {
  final FirebaseFunctions _functions;

  FunctionsService(this._functions);

  // Calls a function by name and returns its answer as a Map.
  Future<Map<String, dynamic>> call(
    String name, [
    Map<String, dynamic>? data,
  ]) async {
    try {
      final result = await _functions.httpsCallable(name).call(data);
      return Map<String, dynamic>.from(result.data as Map? ?? {});
    } on FirebaseFunctionsException catch (e) {
      throw AppException(
        e.message ?? 'Something went wrong on the server.',
        code: e.code,
      );
    }
  }
}