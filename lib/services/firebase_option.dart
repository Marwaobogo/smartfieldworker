import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // If you plan to test your application on Web/Browsers
    if (kIsWeb) {
      return const FirebaseOptions(
  apiKey: "AIzaSyAC2SsdnlDNICPnd8wXAu9JXwVpYQPL58c",
  authDomain: "sfwapp-545d0.firebaseapp.com",
  projectId: "sfwapp-545d0",
  storageBucket: "sfwapp-545d0.firebasestorage.app",
  messagingSenderId: "113070989178",
  appId: "1:113070989178:web:1ed22650c066546c4800c3",
  measurementId: "G-YT92NPHFRM"
      );
    }
    
    // Fallback for Android/iOS native compilation paths
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
    apiKey: "AIzaSyAC2SsdnlDNICPnd8wXAu9JXwVpYQPL58c",
    authDomain: "sfwapp-545d0.firebaseapp.com",
    projectId: "sfwapp-545d0",
    storageBucket: "sfwapp-545d0.firebasestorage.app",
    messagingSenderId: "113070989178",
    appId: "1:113070989178:android:33cd91ab3cacdf984800c3",
    measurementId: "G-YT92NPHFRM",
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }
}