import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/services/app_preferences.dart';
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

  /// The demo session accepts any credentials, so it must never be reachable
  /// in a release build when Firebase fails to start.
  Future<void> _startDemoSession() async {
    if (!kDebugMode) {
      throw Exception(
        'FitTrack could not connect to its server. Please restart the app and try again.',
      );
    }
    await Future.delayed(const Duration(milliseconds: 600));
  }

  /// Decides whether the next sign-in survives closing the app. Browsers
  /// support this directly; on mobile the splash screen checks the setting.
  Future<void> setRememberMe(bool remember) async {
    await AppPreferences.setRememberMe(remember);
    if (kIsWeb) {
      await _auth?.setPersistence(
        remember ? Persistence.LOCAL : Persistence.SESSION,
      );
    }
  }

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
      await _startDemoSession();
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
      await _startDemoSession();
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
      } on PlatformException catch (e) {
        debugPrint('Google Sign-In error: $e');
        throw Exception(
          e.code == GoogleSignIn.kNetworkError
              ? 'No internet connection. Please try again.'
              : 'Google Sign-In is not available right now. Please sign in with your email.',
        );
      }
    } else {
      await _startDemoSession();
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
      await _startDemoSession();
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
        return 'This sign-in method is not available right now.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes and try again.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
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
