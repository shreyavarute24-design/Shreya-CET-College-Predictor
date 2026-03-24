import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_profile.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  UserProfile? _userProfile;
  bool _isLoading = true;
  bool _isInitialized = false;
  String? _error;

  User? get user => _user;
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _user != null;
  String? get error => _error;

  AuthProvider() {
    _init();
  }

  void _init() {
    // ✅ Firebase persists session — this listener fires immediately on app start
    // with the cached user if previously logged in, so no logout on app close
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      if (user != null) {
        _loadUserProfile(user.uid);
      } else {
        _userProfile = null;
        _isLoading = false;
        _isInitialized = true;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      final profileData = await _authService.getUserProfile(uid);
      if (profileData != null) {
        _userProfile = UserProfile.fromJson(profileData);
      } else {
        // ✅ Profile doesn't exist yet — treat as onboarding not complete
        _userProfile = null;
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
      _userProfile = null;
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.signInWithGoogle();
      _user = credential.user;
      await _loadUserProfile(_user!.uid);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to sign in with Google. Please try again.';
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.signInWithEmail(email, password);
      _user = credential.user;
      await _loadUserProfile(_user!.uid);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to sign in';
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.signUpWithEmail(email, password);
      _user = credential.user;
      await _loadUserProfile(_user!.uid);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to sign up';
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _user = null;
      _userProfile = null;
      // ✅ AuthWrapper will automatically show LoginScreen when _user = null
    } catch (e) {
      _error = 'Failed to sign out';
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) return;

    try {
      await _authService.updateUserProfile(_user!.uid, data);
      await _loadUserProfile(_user!.uid);
    } catch (e) {
      _error = 'Failed to update profile';
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    if (_user == null) return;

    try {
      await _authService.completeOnboarding(_user!.uid);
      await _loadUserProfile(_user!.uid);
    } catch (e) {
      _error = 'Failed to complete onboarding';
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'google-sign-in-cancelled':
        return 'Google sign-in was cancelled';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled. Please contact support.';
      case 'DEVELOPER_ERROR':
      case 'developer-error':
        return 'Configuration error. Please contact support.';
      default:
        return 'An error occurred. Please try again';
    }
  }
}