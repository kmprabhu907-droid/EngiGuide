import 'package:firebase_auth/firebase_auth.dart';

class ErrorHandlingService {
  static String getFriendlyMessage(dynamic error) {
    if (error == null) return 'An unexpected error occurred. Please try again.';

    if (error is FirebaseAuthException) {
      switch (error.code.toLowerCase()) {
        case 'operation-not-allowed':
          return 'Email & Password sign-in is disabled in Firebase Console (Authentication -> Sign-in method). Enable Email/Password there or use Google Sign-In.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Invalid email address or password. Please check your credentials.';
        case 'email-already-in-use':
          return 'An account with this email address already exists.';
        case 'weak-password':
          return 'Password is too weak. Please choose a stronger password (at least 6 characters).';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment before trying again.';
        case 'network-request-failed':
          return 'Network connection issue. Please check your internet connection and try again.';
        case 'popup-closed-by-user':
          return 'Google Sign-In was cancelled before completing.';
        case 'unauthorized-domain':
          return 'This domain is not authorized for Firebase Authentication.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with this email using a different sign-in method.';
      }
    }

    final String errStr = error.toString().toLowerCase();

    if (errStr.contains('operation-not-allowed') || errStr.contains('password_login_disabled')) {
      return 'Email & Password sign-in is disabled in Firebase Console (Authentication -> Sign-in method). Enable Email/Password there or use Google Sign-In.';
    }
    if (errStr.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (errStr.contains('user-disabled')) {
      return 'This account has been disabled. Please contact support.';
    }
    if (errStr.contains('permission-denied') || errStr.contains('permission denied')) {
      return "You don't have permission to perform this action.";
    }
    if (errStr.contains('network-request-failed') || errStr.contains('network_error') || errStr.contains('socketexception')) {
      return "Network connection issue. Please check your internet connection and try again.";
    }
    if (errStr.contains('user-not-found') || errStr.contains('wrong-password') || errStr.contains('invalid-credential') || errStr.contains('invalid_login_credentials')) {
      return "Invalid email address or password. Please check your credentials.";
    }
    if (errStr.contains('email-already-in-use') || errStr.contains('email_exists')) {
      return "An account with this email address already exists.";
    }
    if (errStr.contains('weak-password') || errStr.contains('weak_password')) {
      return "Password is too weak. Please choose a stronger password (at least 6 characters).";
    }
    if (errStr.contains('quota-exceeded') || errStr.contains('resource-exhausted')) {
      return "Daily request limit reached. Please try again later.";
    }
    if (errStr.contains('too-many-requests') || errStr.contains('too_many_attempts')) {
      return "Too many attempts. Please wait a moment before trying again.";
    }
    if (errStr.contains('popup-closed-by-user') || errStr.contains('sign_in_canceled')) {
      return 'Google Sign-In was cancelled before completing.';
    }
    if (errStr.contains('unauthorized-domain')) {
      return 'This domain is not authorized for Firebase Authentication.';
    }
    if (errStr.contains('api 10') || errStr.contains('apiexception: 10')) {
      return 'Google Sign-In requires Android SHA-1 to be configured in Firebase Console.';
    }

    return "Something went wrong. Please try again or restart the application.";
  }
}
