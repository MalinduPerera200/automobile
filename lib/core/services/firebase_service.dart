import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../exceptions/app_exceptions.dart';

/// Firebase service for authentication and Firestore operations
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Getters
  FirebaseAuth get auth => _auth;
  FirebaseFirestore get firestore => _firestore;
  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => _auth.currentUser != null;

  /// Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user profile
      await userCredential.user?.updateDisplayName(name);

      // Create user document in Firestore
      await _createUserDocument(
        uid: userCredential.user!.uid,
        email: email,
        name: name,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? e.code, code: e.code);
    } catch (e) {
      throw AuthException(message: 'Sign up failed: ${e.toString()}');
    }
  }

  /// Sign in with email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? e.code, code: e.code);
    } catch (e) {
      throw AuthException(message: 'Sign in failed: ${e.toString()}');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AuthException(
        message: 'Sign out failed: ${e.toString()}',
      );
    }
  }

  /// Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      throw FirestoreException(
        message: 'Failed to fetch user data: ${e.toString()}',
      );
    }
  }

  /// Update user data in Firestore
  Future<void> updateUserData({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
    } catch (e) {
      throw FirestoreException(
        message: 'Failed to update user data: ${e.toString()}',
      );
    }
  }

  /// Create user document in Firestore
  Future<void> _createUserDocument({
    required String uid,
    required String email,
    required String name,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email,
        'name': name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException(
        message: 'Failed to create user document: ${e.toString()}',
      );
    }
  }

  /// Check if email exists
  /// Note: This method uses a workaround since fetchSignInMethodsForEmail is deprecated
  Future<bool> emailExists(String email) async {
    try {
      // Try to send a password reset email - if it fails with user-not-found, email doesn't exist
      await _auth.sendPasswordResetEmail(email: email);
      return true; // Email exists
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return false; // Email doesn't exist
      }
      throw AuthException(
        message: 'Failed to check email: ${e.toString()}',
      );
    } catch (e) {
      throw AuthException(
        message: 'Failed to check email: ${e.toString()}',
      );
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? e.code, code: e.code);
    } catch (e) {
      throw AuthException(message: 'Failed to send reset email: ${e.toString()}');
    }
  }

  /// Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // User cancelled — not an error, just return null-ish
      if (googleUser == null) {
        throw AuthException(
          message: 'Google sign-in cancelled by user',
          code: 'cancelled',
        );
      }

      // Obtain the auth details from the user
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      // Create user document in Firestore if it doesn't exist
      final uid = userCredential.user!.uid;
      final userDoc = await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists) {
        await _createUserDocument(
          uid: uid,
          email: userCredential.user!.email ?? '',
          name: userCredential.user!.displayName ?? 'User',
        );
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? e.code, code: e.code);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: 'Google sign-in failed: ${e.toString()}');
    }
  }
}
