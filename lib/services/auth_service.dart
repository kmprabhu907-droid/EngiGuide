import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth? _authOverride;
  final GoogleSignIn? _googleSignInOverride;

  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _authOverride = firebaseAuth,
        _googleSignInOverride = googleSignIn;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (_) {
      return Stream.value(null);
    }
  }

  // Register with Email & Password
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final cleanName = displayName?.trim();
      if (cleanName != null && cleanName.isNotEmpty && cred.user != null) {
        try {
          await cred.user!.updateDisplayName(cleanName);
          await cred.user!.reload();
        } catch (e) {
          debugPrint('AuthService updateDisplayName warning: $e');
        }
      }
      return cred;
    } catch (e) {
      debugPrint('AuthService signUp error: $e');
      rethrow;
    }
  }

  // Login with Email & Password
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      debugPrint('AuthService signIn error: $e');
      rethrow;
    }
  }

  // Password Reset
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      debugPrint('AuthService resetPassword error: $e');
      rethrow;
    }
  }

  // Google Sign In (Mobile & Web)
  Future<UserCredential?> signInWithGoogle({String? serverClientId}) async {
    try {
      if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        return await _auth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignIn googleSignIn =
            _googleSignInOverride ?? GoogleSignIn(serverClientId: serverClientId);
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) return null;
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        return await _auth.signInWithCredential(credential);
      }
    } catch (e) {
      debugPrint('AuthService Google Sign In error: $e');
      rethrow;
    }
  }

  // Sign Out (isolates GoogleSignIn errors & timeouts so FirebaseAuth signOut always runs)
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        final googleSignIn = _googleSignInOverride ?? GoogleSignIn();
        final signedIn = await googleSignIn.isSignedIn().timeout(
              const Duration(seconds: 3),
              onTimeout: () => false,
            );
        if (signedIn) {
          await googleSignIn.signOut().timeout(const Duration(seconds: 3));
        }
      } catch (e) {
        debugPrint('AuthService Google signOut warning: $e');
      }
    }
    try {
      await _auth.signOut().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('AuthService signOut error: $e');
    }
  }
}
