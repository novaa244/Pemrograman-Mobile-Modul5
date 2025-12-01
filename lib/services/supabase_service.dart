import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  final logger = Logger();

  late SupabaseClient _client;

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal() {
    _client = Supabase.instance.client;
  }

  SupabaseClient get client => _client;

  // ===========================
  // 🔵 AUTHENTICATION METHODS
  // ===========================

  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );
      logger.i('User signed up: $email');
      return response;
    } catch (e) {
      logger.e('Sign up error: $e');
      rethrow;
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      logger.i('User signed in: $email');
      return response;
    } catch (e) {
      logger.e('Sign in error: $e');
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      logger.i('User signed out');
    } catch (e) {
      logger.e('Sign out error: $e');
      rethrow;
    }
  }

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Check if user is logged in
  bool get isLoggedIn => _client.auth.currentUser != null;

  /// Get user session
  Session? get currentSession => _client.auth.currentSession;

  // ===========================
  // 🔵 USER DATA METHODS
  // ===========================

  /// Save user profile to database
  Future<void> saveUserProfile({
    required String userId,
    required String email,
    required String name,
    String? phone,
  }) async {
    try {
      await _client.from('profiles').upsert({
        'id': userId,
        'email': email,
        'name': name,
        'phone': phone,
        'created_at': DateTime.now().toIso8601String(),
      });
      logger.i('User profile saved: $email');
    } catch (e) {
      logger.e('Error saving user profile: $e');
      rethrow;
    }
  }

  /// Get user profile from database
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (e) {
      logger.e('Error fetching user profile: $e');
      return null;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String userId,
    String? name,
    String? phone,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (phone != null) updateData['phone'] = phone;

      await _client.from('profiles').update(updateData).eq('id', userId);
      logger.i('User profile updated: $userId');
    } catch (e) {
      logger.e('Error updating user profile: $e');
      rethrow;
    }
  }
}
