import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../../../../core/exceptions/app_exceptions.dart';

/// Auth state enum
enum AuthState { initial, loading, authenticated, unauthenticated, error }

/// Auth controller using ChangeNotifier
class AuthController extends ChangeNotifier {
  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  UserModel? _currentUser;
  AuthState _state = AuthState.initial;
  String? _errorMessage;
  String? _errorCode;
  StreamSubscription<User?>? _authStateSubscription;

  // Getters
  UserModel? get currentUser => _currentUser;
  AuthState get state => _state;
  bool get isLoading => _state == AuthState.loading;
  bool get isLoggedIn => _state == AuthState.authenticated;
  String? get errorMessage => _errorMessage;
  String? get errorCode => _errorCode;

  /// Initialize auth state
  void initializeAuth() {
    _authStateSubscription = _repository.authStateChanges.listen((user) {
      if (user != null) {
        _state = AuthState.authenticated;
        _currentUser = UserModel(
          id: user.uid,
          email: user.email ?? '',
          name: user.displayName,
        );
      } else {
        _state = AuthState.unauthenticated;
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  /// Login with email and password
  Future<bool> login({required String email, required String password}) async {
    _setState(AuthState.loading);
    try {
      _currentUser = await _repository.login(
        email: email,
        password: password,
      );
      _setState(AuthState.authenticated);
      _errorMessage = null;
      _errorCode = null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } on FirebaseException catch (e) {
      // Catches Firestore and other Firebase errors (e.g. from Firestore user doc creation)
      _errorMessage = e.message ?? e.code;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Login failed: ${e.toString()}';
      _errorCode = 'unknown';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setState(AuthState.loading);
    try {
      _currentUser = await _repository.signUp(
        name: name,
        email: email,
        password: password,
      );
      _setState(AuthState.authenticated);
      _errorMessage = null;
      _errorCode = null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } on FirebaseException catch (e) {
      _errorMessage = e.message ?? e.code;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Sign up failed: ${e.toString()}';
      _errorCode = 'unknown';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    _setState(AuthState.loading);
    try {
      await _repository.sendPasswordResetEmail(email);
      _setState(AuthState.unauthenticated);
      _errorMessage = null;
      _errorCode = null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Failed to send reset email: ${e.toString()}';
      _errorCode = 'unknown';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    _setState(AuthState.loading);
    try {
      _currentUser = await _repository.signInWithGoogle();
      _setState(AuthState.authenticated);
      _errorMessage = null;
      _errorCode = null;
      return true;
    } on AuthException catch (e) {
      // User cancelled the Google sign-in dialog — reset quietly, no error shown
      if (e.code == 'cancelled') {
        _setState(AuthState.unauthenticated);
        _errorMessage = null;
        _errorCode = null;
        return false;
      }
      _errorMessage = e.message;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } on FirebaseException catch (e) {
      _errorMessage = e.message ?? e.code;
      _errorCode = e.code;
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _errorMessage = 'Google sign-in failed: ${e.toString()}';
      _errorCode = 'unknown';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _repository.logout();
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _errorMessage = null;
      _errorCode = null;
    } catch (e) {
      _errorMessage = 'Logout failed: ${e.toString()}';
      _errorCode = 'unknown';
      _setState(AuthState.error);
    }
  }

  /// Clear error message and reset state to unauthenticated
  void clearError() {
    _errorMessage = null;
    _errorCode = null;
    // Only reset to unauthenticated if currently in error state
    // (authenticated state should not be clobbered)
    if (_state == AuthState.error) {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  /// Set state and notify listeners
  void _setState(AuthState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}
