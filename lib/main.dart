import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Ensure Flutter is initialized before Firebase.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using the generated configuration.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Start the Smart Campus application.
  runApp(const SmartCampusApp());
}