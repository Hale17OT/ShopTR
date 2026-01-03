import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  Completer<void>? _loadCompleter;
  
  AuthNotifier() : super(AuthState.initial()) {
    _loadAuth();
  }

  // Wait for auth to finish loading
  Future<void> waitForAuthLoad() async {
    if (_loadCompleter != null) {
      await _loadCompleter!.future;
    }
  }

  Future<void> _loadAuth() async {
    _loadCompleter = Completer<void>();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userJson = prefs.getString('user_data');
    final loginTimestamp = prefs.getInt('login_timestamp');
    
    if (token != null && userJson != null) {
      try {
        // If login timestamp exists, check if session has expired (3 months = 90 days)
        if (loginTimestamp != null) {
          final loginTime = DateTime.fromMillisecondsSinceEpoch(loginTimestamp);
          final now = DateTime.now();
          final sessionAge = now.difference(loginTime);
          const sessionDuration = Duration(days: 90); // 3 months
          
          if (sessionAge > sessionDuration) {
            // Session expired, clear auth
            await _clearAuth();
            state = AuthState.unauthenticated();
            _loadCompleter?.complete();
            return;
          }
        } else {
          // Backward compatibility: if no timestamp exists, set one now
          // This handles old sessions - they'll get a new 3-month timer
          await prefs.setInt('login_timestamp', DateTime.now().millisecondsSinceEpoch);
        }
        
        final user = User.fromJson(userJson);
        state = AuthState.authenticated(user, token);
      } catch (e) {
        await _clearAuth();
      }
    }
    _loadCompleter?.complete();
  }

  Future<void> login(String email, String password) async {
    try {
      state = AuthState.loading();
      final response = await ApiService.login(email, password);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', response['token']);
      // Store user as JSON string
      final userData = response['user'];
      final userJson = userData is String 
          ? userData 
          : jsonEncode(userData);
      await prefs.setString('user_data', userJson);
      // Store login timestamp for expiration check
      await prefs.setInt('login_timestamp', DateTime.now().millisecondsSinceEpoch);
      
      // Parse user from the response
      final user = User.fromJson(userData);
      state = AuthState.authenticated(user, response['token']);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> logout() async {
    await _clearAuth();
    state = AuthState.unauthenticated();
  }

  Future<void> _clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await prefs.remove('login_timestamp');
  }

  bool get isAuthenticated => state is AuthenticatedAuthState;
  User? get currentUser => state is AuthenticatedAuthState 
    ? (state as AuthenticatedAuthState).user 
    : null;
}

abstract class AuthState {
  const AuthState();
  
  factory AuthState.initial() => const UnauthenticatedAuthState();
  factory AuthState.loading() => const LoadingAuthState();
  factory AuthState.authenticated(User user, String token) => AuthenticatedAuthState(user, token);
  factory AuthState.unauthenticated() => const UnauthenticatedAuthState();
  factory AuthState.error(String message) => ErrorAuthState(message);
}

class UnauthenticatedAuthState extends AuthState {
  const UnauthenticatedAuthState();
}

class LoadingAuthState extends AuthState {
  const LoadingAuthState();
}

class AuthenticatedAuthState extends AuthState {
  final User user;
  final String token;
  
  const AuthenticatedAuthState(this.user, this.token);
}

class ErrorAuthState extends AuthState {
  final String message;
  const ErrorAuthState(this.message);
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

