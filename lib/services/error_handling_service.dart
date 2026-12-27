import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class ErrorHandlingService {
  static String getFriendlyMessage(dynamic error) {
    if (error == null) return 'An unexpected error occurred. Please try again.';

    if (error is FirebaseException) {
      final normalizedCode =
          error.code.toLowerCase().replaceFirst('auth/', '').replaceAll('_', '-');
      switch (normalizedCode) {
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
        case 'cancelled-popup-request':
          return 'Google Sign-In was cancelled before completing.';
        case 'popup-blocked':
          return 'Google Sign-In popup was blocked by your browser. Please allow popups for this site and try again.';
        case 'unauthorized-domain':
          return 'Google Sign-In is not authorized for this website domain yet. Add this domain under Firebase Console (Authentication -> Settings -> Authorized domains), or continue with Guest Mode.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with this email using a different sign-in method.';
        case 'internal-error':
          return 'Authentication service returned an internal error. On the live web app, check Authorized Domains and enabled sign-in methods in Firebase Console, or try Guest Mode.';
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
    if (errStr.contains('popup-closed-by-user') ||
        errStr.contains('popup_closed_by_user') ||
        errStr.contains('cancelled-popup-request') ||
        errStr.contains('cancelled_popup_request') ||
        errStr.contains('sign_in_canceled')) {
      return 'Google Sign-In was cancelled before completing.';
    }
    if (errStr.contains('popup-blocked') || errStr.contains('popup_blocked')) {
      return 'Google Sign-In popup was blocked by your browser. Please allow popups for this site and try again.';
    }
    if (errStr.contains('unauthorized-domain') ||
        errStr.contains('unauthorized_domain') ||
        errStr.contains('unauthorized domain')) {
      return 'Google Sign-In is not authorized for this website domain yet. Add this domain under Firebase Console (Authentication -> Settings -> Authorized domains), or continue with Guest Mode.';
    }
    if (errStr.contains('api 10') || errStr.contains('apiexception: 10')) {
      return 'Google Sign-In requires Android SHA-1 to be configured in Firebase Console.';
    }

    return "Something went wrong. Please try again or restart the application.";
  }
}
