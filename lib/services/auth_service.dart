import 'package:logger/logger.dart';
import '../models/user_model.dart';
import 'supabase_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final logger = Logger();
  final supabaseService = SupabaseService();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  User? _currentUser;

  // ===========================
  // 🔵 SIGNUP
  // ===========================
  Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      // Validate inputs
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        return {
          'success': false,
          'message': 'Semua field harus diisi',
          'user': null,
        };
      }

      // Validate email format
      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'message': 'Format email tidak valid',
          'user': null,
        };
      }

      // Validate password strength
      if (password.length < 6) {
        return {
          'success': false,
          'message': 'Password minimal 6 karakter',
          'user': null,
        };
      }

      // Sign up with Supabase
      final authResponse = await supabaseService.signUpWithEmail(
        email: email,
        password: password,
      );

      final supabaseUser = authResponse.user;
      if (supabaseUser == null) {
        return {
          'success': false,
          'message': 'Gagal membuat akun',
          'user': null,
        };
      }

      // Save user profile to database
      await supabaseService.saveUserProfile(
        userId: supabaseUser.id,
        email: email,
        name: name,
        phone: phone,
      );

      // Create local User object
      final user = User(
        id: supabaseUser.id,
        email: email,
        name: name,
        phone: phone,
        createdAt: DateTime.now(),
      );

      logger.i('User registered: $email');

      return {
        'success': true,
        'message': 'Pendaftaran berhasil',
        'user': user,
      };
    } catch (e) {
      logger.e('Signup error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
        'user': null,
      };
    }
  }

  // ===========================
  // 🔵 LOGIN
  // ===========================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'message': 'Email dan password harus diisi',
          'user': null,
        };
      }

      // Sign in with Supabase
      final authResponse = await supabaseService.signInWithEmail(
        email: email,
        password: password,
      );

      final supabaseUser = authResponse.user;
      if (supabaseUser == null) {
        return {
          'success': false,
          'message': 'Email atau password salah',
          'user': null,
        };
      }

      // Get user profile from database
      final profileData = await supabaseService.getUserProfile(supabaseUser.id);

      if (profileData == null) {
        return {
          'success': false,
          'message': 'Data user tidak ditemukan',
          'user': null,
        };
      }

      // Create local User object
      final user = User(
        id: supabaseUser.id,
        email: profileData['email'] as String? ?? email,
        name: profileData['name'] as String? ?? '',
        phone: profileData['phone'] as String?,
        createdAt: DateTime.parse(profileData['created_at'] as String? ?? DateTime.now().toIso8601String()),
      );

      _currentUser = user;

      logger.i('User logged in: $email');

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': user,
      };
    } catch (e) {
      logger.e('Login error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
        'user': null,
      };
    }
  }

  // ===========================
  // 🔵 LOGOUT
  // ===========================
  Future<void> logout() async {
    try {
      await supabaseService.signOut();
      _currentUser = null;
      logger.i('User logged out');
    } catch (e) {
      logger.e('Logout error: $e');
      rethrow;
    }
  }

  // ===========================
  // 🔵 GET CURRENT USER
  // ===========================
  User? get currentUser => _currentUser;

  bool get isLoggedIn => supabaseService.isLoggedIn;

  // ===========================
  // 🔵 HELPER METHODS
  // ===========================
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  // Check login status and restore session
  Future<void> checkLoginStatus() async {
    try {
      final supabaseUser = supabaseService.currentUser;
      
      if (supabaseUser != null) {
        // User is logged in, fetch their profile
        final profileData = await supabaseService.getUserProfile(supabaseUser.id);
        
        if (profileData != null) {
          _currentUser = User(
            id: supabaseUser.id,
            email: profileData['email'] as String? ?? '',
            name: profileData['name'] as String? ?? '',
            phone: profileData['phone'] as String?,
            createdAt: DateTime.parse(profileData['created_at'] as String? ?? DateTime.now().toIso8601String()),
          );
          logger.i('Session restored for: ${supabaseUser.email}');
        }
      }
    } catch (e) {
      logger.e('Error checking login status: $e');
    }
  }
}
