import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core/firebase_core.dart' as firebase_core;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseConfig {
  static FirebaseOptions get firebaseOptions => const FirebaseOptions(
    apiKey:            "AIzaSyAzLpuZKHCyFODXXX4Hcg8AEFe5krSAsjI",
    authDomain:        "cet-college-predictor.firebaseapp.com",
    projectId:         "cet-college-predictor",
    storageBucket:     "cet-college-predictor.firebasestorage.app",
    messagingSenderId: "20946318661",
    // ✅ ANDROID appId (from google-services.json)
    appId:             "1:20946318661:android:afb4b3ed7859936d60ba2c",
  );

  static FirebaseAuth?  _auth;
  static GoogleSignIn?  _googleSignIn;
  static bool           _isInitialized = false;

  static FirebaseAuth get auth {
    _auth ??= FirebaseAuth.instance;
    return _auth!;
  }

  static GoogleSignIn get googleSignIn {
    // ✅ serverClientId enables Google Sign-In on Android correctly
    _googleSignIn ??= GoogleSignIn(
      serverClientId: '20946318661-0goc5stmb6jaj2e82b46si1efhf4ade4.apps.googleusercontent.com',
    );
    return _googleSignIn!;
  }

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await firebase_core.Firebase.initializeApp(options: firebaseOptions);

      // ✅ FIX AUTO-LOGOUT: Firebase Auth on Android already persists by default
      // using the device's local storage. setPersistence(LOCAL) is a Web-only API
      // and throws on mobile — so we DO NOT call it here.
      // On Android, the user stays logged in across app restarts automatically.

      _isInitialized = true;
    } catch (e) {
      if (e.toString().contains('already exists')) {
        _isInitialized = true;
        return;
      }
      rethrow;
    }
  }
}