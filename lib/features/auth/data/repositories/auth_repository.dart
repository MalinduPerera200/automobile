import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/exceptions/app_exceptions.dart';
import '../models/user_model.dart';

/// Handles auth-related API calls and data persistence using Firebase
class AuthRepository {
  final FirebaseService _firebaseService;

  AuthRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  /// Sign in with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final userCredential = await _firebaseService.signIn(
      email: email,
      password: password,
    );

    final user = userCredential.user;
    if (user == null) throw AuthException(message: 'User not found');

    try {
      // Fetch user data from Firestore
      final userData = await _firebaseService.getUserData(user.uid);
      return UserModel(
        id: user.uid,
        email: user.email ?? '',
        name: userData?['name'] ?? user.displayName,
      );
    } on FirebaseException catch (e) {
      throw AuthException(message: e.message ?? e.code, code: e.code);
    }
  }

  /// Sign up with email and password
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final userCredential = await _firebaseService.signUp(
      email: email,
      password: password,
      name: name,
    );

    final user = userCredential.user;
    if (user == null) throw AuthException(message: 'User creation failed');

    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      name: name,
    );
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseService.sendPasswordResetEmail(email);
  }

  /// Sign in with Google
  Future<UserModel> signInWithGoogle() async {
    final userCredential = await _firebaseService.signInWithGoogle();

    final user = userCredential.user;
    if (user == null) throw AuthException(message: 'Google sign-in failed');

    try {
      // Fetch user data from Firestore
      final userData = await _firebaseService.getUserData(user.uid);
      return UserModel(
        id: user.uid,
        email: user.email ?? '',
        name: userData?['name'] ?? user.displayName,
      );
    } on FirebaseException catch (e) {
      throw AuthException(message: e.message ?? e.code, code: e.code);
    }
  }

  /// Sign out
  Future<void> logout() async {
    await _firebaseService.signOut();
  }

  /// Get current user
  Future<UserModel?> getCurrentUser() async {
    final user = _firebaseService.currentUser;
    if (user == null) return null;

    final userData = await _firebaseService.getUserData(user.uid);

    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      name: userData?['name'] ?? user.displayName,
    );
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _firebaseService.isAuthenticated;

  /// Get current user stream
  Stream<User?> get authStateChanges => _firebaseService.auth.authStateChanges();
}
