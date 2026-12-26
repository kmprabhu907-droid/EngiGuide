import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/error_handling_service.dart';

class AuthProvider with ChangeNotifier {
  static const String _guestModePrefKey = 'engiguide_guest_mode_active';
  final AuthService _authService;

  User? _user;
  bool _isLoading = false;
  bool _isGuestMode = false;
  String? _errorMessage;

  User? get user => _user;
  User? get currentUser => _user;
  bool get isLoading => _isLoading;
  bool get isGuestMode => _isGuestMode;
  bool get isAuthenticated => _user != null || _isGuestMode;
  String? get errorMessage => _errorMessage;

  AuthProvider({AuthService? authService}) : _authService = authService ?? AuthService() {
    try {
      _user = _authService.currentUser;
      _authService.authStateChanges.listen((User? u) {
        _user = u;
        if (u != null) {
          _isGuestMode = false;
        }
        notifyListeners();
      });
    } catch (_) {}
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _setGuestModePreference(bool active) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_guestModePrefKey, active);
    } catch (_) {}
  }

  Future<void> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedGuest = prefs.getBool(_guestModePrefKey) ?? false;
      if (_user == null && savedGuest != _isGuestMode) {
        _isGuestMode = savedGuest;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> enableGuestMode() async {
    _isGuestMode = true;
    _errorMessage = null;
    notifyListeners();
    await _setGuestModePreference(true);
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cred = await _authService.signInWithEmail(email: email, password: password);
      _user = cred?.user ?? _authService.currentUser;
      _isGuestMode = false;
      await _setGuestModePreference(false);
      _isLoading = false;
      notifyListeners();
      return _user != null || cred != null;
    } catch (e) {
      _errorMessage = ErrorHandlingService.getFriendlyMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String email, String password, {String? displayName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cred = await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      _user = cred?.user ?? _authService.currentUser;
      _isGuestMode = false;
      await _setGuestModePreference(false);
      _isLoading = false;
      notifyListeners();
      return _user != null || cred != null;
    } catch (e) {
      _errorMessage = ErrorHandlingService.getFriendlyMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorHandlingService.getFriendlyMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cred = await _authService.signInWithGoogle();
      _user = cred?.user ?? _authService.currentUser;
      if (_user != null) {
        _isGuestMode = false;
        await _setGuestModePreference(false);
      }
      _isLoading = false;
      notifyListeners();
      return _user != null;
    } catch (e) {
      _errorMessage = ErrorHandlingService.getFriendlyMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signOut();
    } catch (e) {
      debugPrint('AuthProvider signOut warning: $e');
    } finally {
      _user = null;
      _isGuestMode = false;
      await _setGuestModePreference(false);
      _isLoading = false;
      notifyListeners();
    }
  }
}
