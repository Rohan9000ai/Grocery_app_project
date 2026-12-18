import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

// The app starts here.
Future<void> main() async {
  // Needed before running any async code in main().
  WidgetsFlutterBinding.ensureInitialized();

  // Connect the app to our Firebase project.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ProviderScope is required by Riverpod (our state management).
  runApp(const ProviderScope(child: PetalApp()));
}