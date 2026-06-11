import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sfw_app/services/firebase_option.dart';
import 'login.dart'; // Points to your login file

void main() async {
  // 1. Ensure bindings are ready
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Wrap EVERYTHING in a sweeping try/catch block
  try {
    print("Checking Firebase apps...");
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print("Firebase successfully initialized from scratch.");
    } else {
      print("Firebase already exists, proceeding safely.");
    }
  } catch (duplicateError) {
    // This catches the [core/duplicate-app] exception and forces the app to continue anyway
    print("Caught Firebase duplicate app error safely: $duplicateError");
  }

  // 3. This MUST run no matter what happens above
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SFW APP',
      home: const LoginPage(),
    );
  }
}