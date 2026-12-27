import 'package:flutter_riverpod/flutter_riverpod.dart';

// Becomes true after the splash has been shown for 1.5 seconds,
// so the logo is visible even when login checking is instant.
final splashFinishedProvider = FutureProvider<bool>((ref) async {
  await Future.delayed(const Duration(milliseconds: 1500));
  return true;
});