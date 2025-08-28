
// Notifier for authentication state management.
//-----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mini_ecommerce_app/services/auth_services.dart';


class AuthNotifier with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _currentUser;
  bool _isLoading = false;

  AuthNotifier() {
    // This is the correct way to listen for authentication state changes.
    // authStateChanges() returns a Stream<User?>.
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
    });
  }

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;

  Future<void> signInWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    // The correct method name is signInWithEmail, not signInWithEmailAndPassword.
    await _authService.signInWithEmail(email, password);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUpWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    await _authService.signUpWithEmail(email, password);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    await _authService.signInWithGoogle();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}
