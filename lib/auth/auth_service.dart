import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dharma/service/user_profile_service.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserProfileService _userProfileService = UserProfileService();
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // sing in

  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      // sign user in
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  // sign up
  Future<UserCredential> signUpWithEmailPassword(String email, password) async {
    try {
      // create user
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // save user info if it dosn't already
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  /// Opens the Google account chooser. Returns null when the user dismisses it.
  /// On success, the user's profile is created or updated in Firestore.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      UserCredential userCredential;
      GoogleSignInAccount? googleUser;

      if (kIsWeb) {
        userCredential = await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          return null;
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('Google sign-in did not return a user.');
      }

      await _userProfileService.ensureProfile(
        uid: user.uid,
        email: user.email ?? googleUser?.email ?? '',
        name: user.displayName ?? googleUser?.displayName ?? '',
        photoUrl: user.photoURL,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_firebaseAuthMessage(e));
    } on FirebaseException catch (e) {
      throw AuthFailure('Could not save your profile: ${e.message ?? e.code}');
    } on PlatformException catch (e) {
      throw AuthFailure(_platformMessage(e));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'Google sign-in failed. Check your internet connection and try again.',
      );
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  User? getCurrentUser() => _auth.currentUser;

  // Kept for compatibility with the existing misspelled method name.
  User? getCurrenUser() => getCurrentUser();

  String _firebaseAuthMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'invalid-credential':
        return 'The Google sign-in credentials are invalid. Please try again.';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled in Firebase Authentication.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  String _platformMessage(PlatformException error) {
    if (error.code == 'network_error') {
      return 'Network error. Check your connection and try again.';
    }
    if (error.code == 'sign_in_failed') {
      return 'Google sign-in failed. Verify your Android SHA-1 and web OAuth configuration.';
    }
    return error.message ?? 'Google sign-in failed. Please try again.';
  }
}
