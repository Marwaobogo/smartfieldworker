
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sfw_app/services/firebase_option.dart'; // Generated automatically by FlutterFire CLI

class FirebaseConfig {
  // Private constructor to prevent instantiation
  FirebaseConfig._();

  // Centralized singletons for easy app-wide access
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// Initializes Firebase with platform-specific options.
  /// Call this inside your main.dart file before runApp().
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Optional: Add global Firestore settings here if needed
    firestore.settings = const Settings(
      persistenceEnabled: true, // Enables offline access out of the box
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }
}