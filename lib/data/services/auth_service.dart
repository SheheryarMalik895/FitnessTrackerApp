import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthService {
  FirebaseAuth? get _auth {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance;
      }
    } catch (_) {
      // Firebase not initialized
    }
    return null;
  }

  bool get isFirebaseAvailable => _auth != null;

  User? get currentFirebaseUser => _auth?.currentUser;

  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final firebaseAuth = _auth;
    if (firebaseAuth != null) {
      try {
        final credential = await firebaseAuth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          throw Exception('Unable to retrieve user credentials. Please try again.');
        }
        return UserModel(
          id: user.uid,
          name: user.displayName ?? email.split('@').first,
          email: user.email ?? email,
          profileImage: user.photoURL,
        );
      } on FirebaseAuthException catch (e) {
        throw _handleFirebaseAuthError(e);
      }
    } else {
      // Graceful offline / demo user session for UI flow
      await Future.delayed(const Duration(milliseconds: 600));
      return UserModel(
        id: 'demo_user_123',
        name: email.split('@').first,
        email: email,
      );
    }
  }

  Future<UserModel> registerWithEmailPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final firebaseAuth = _auth;
    if (firebaseAuth != null) {
      try {
        final credential = await firebaseAuth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          throw Exception('Unable to create account. Please try again.');
        }
        await user.updateDisplayName(name.trim());
        return UserModel(
          id: user.uid,
          name: name.trim(),
          email: user.email ?? email,
        );
      } on FirebaseAuthException catch (e) {
        throw _handleFirebaseAuthError(e);
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 600));
      return UserModel(
        id: 'demo_user_123',
        name: name.trim(),
        email: email,
      );
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    final firebaseAuth = _auth;
    if (firebaseAuth != null) {
      try {
        UserCredential credential;
        if (kIsWeb) {
          final GoogleAuthProvider googleProvider = GoogleAuthProvider();
          googleProvider.addScope('email');
          googleProvider.addScope('profile');
          credential = await firebaseAuth.signInWithPopup(googleProvider);
        } else {
          final GoogleSignIn googleSignIn = GoogleSignIn();
          final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
          if (googleUser == null) {
            // User cancelled Google Sign-In
            return null;
          }
          final GoogleSignInAuthentication googleAuth =
              await googleUser.authentication;
          final OAuthCredential authCredential = GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          );
          credential = await firebaseAuth.signInWithCredential(authCredential);
        }

        final user = credential.user;
        if (user == null) {
          throw Exception('Google Sign-In failed to retrieve user.');
        }

        return UserModel(
          id: user.uid,
          name: user.displayName ?? user.email?.split('@').first ?? 'Google User',
          email: user.email ?? '',
          profileImage: user.photoURL,
        );
      } on FirebaseAuthException catch (e) {
        throw _handleFirebaseAuthError(e);
      } catch (e) {
        throw Exception(e.toString().replaceAll('Exception:', '').trim());
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 600));
      return UserModel(
        id: 'demo_google_user',
        name: 'Google User',
        email: 'googleuser@gmail.com',
      );
    }
  }

  Future<void> sendPasswordReset(String email) async {
    final firebaseAuth = _auth;
    if (firebaseAuth != null) {
      try {
        await firebaseAuth.sendPasswordResetEmail(email: email.trim());
      } on FirebaseAuthException catch (e) {
        throw _handleFirebaseAuthError(e);
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 400));
    }
  }

  Future<void> signOut() async {
    final firebaseAuth = _auth;
    if (firebaseAuth != null) {
      await firebaseAuth.signOut();
    }
    try {
      if (!kIsWeb) {
        await GoogleSignIn().signOut();
      }
    } catch (_) {}
  }

  String _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'operation-not-allowed':
        return 'Google Sign-in is not enabled in Firebase Console. Go to Authentication > Sign-in method to enable it.';
      case 'popup-closed-by-user':
        return 'Google Sign-In popup was closed before completing.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'invalid-email':
        return 'The email address entered is not valid.';
      case 'weak-password':
        return 'The password is too weak. Please use a stronger password.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return e.message ?? 'Authentication error occurred (${e.code}).';
    }
  }
}
