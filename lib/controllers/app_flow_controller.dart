import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppFlowController extends ChangeNotifier {
  static const _seenOnboardingKey = 'seen_onboarding';
  static const _isAuthenticatedKey = 'is_authenticated';
  static const _isFirstTimeUserKey = 'is_first_time_user';
  static const _setupCompletedKey = 'setup_completed';
  static const _userEmailKey = 'user_email';

  bool _isInitialized = false;
  bool _hasSeenOnboarding = false;
  bool _isAuthenticated = false;
  bool _isFirstTimeUser = true;
  bool _setupCompleted = false;
  String? _userEmail;

  bool get isInitialized => _isInitialized;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isAuthenticated => _isAuthenticated;
  bool get isFirstTimeUser => _isFirstTimeUser;
  bool get setupCompleted => _setupCompleted;
  String? get userEmail => _userEmail;
  bool get needsSetup =>
      _isAuthenticated && _isFirstTimeUser && !_setupCompleted;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool(_seenOnboardingKey) ?? false;
    _isAuthenticated = prefs.getBool(_isAuthenticatedKey) ?? false;
    _isFirstTimeUser = prefs.getBool(_isFirstTimeUserKey) ?? true;
    _setupCompleted = prefs.getBool(_setupCompletedKey) ?? false;
    _userEmail = prefs.getString(_userEmailKey);
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenOnboardingKey, true);
    notifyListeners();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _userEmail = email;
    _isAuthenticated = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isAuthenticatedKey, true);
    await prefs.setString(_userEmailKey, email);
    notifyListeners();
  }

  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    _userEmail = email;
    _isAuthenticated = true;
    _isFirstTimeUser = true;
    _setupCompleted = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isAuthenticatedKey, true);
    await prefs.setBool(_isFirstTimeUserKey, true);
    await prefs.setBool(_setupCompletedKey, false);
    await prefs.setString(_userEmailKey, email);
    notifyListeners();
  }

  Future<void> completeSetup() async {
    _isFirstTimeUser = false;
    _setupCompleted = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isFirstTimeUserKey, false);
    await prefs.setBool(_setupCompletedKey, true);
    notifyListeners();
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isAuthenticatedKey, false);
    notifyListeners();
  }
}
