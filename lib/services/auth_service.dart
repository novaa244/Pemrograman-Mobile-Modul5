import 'package:logger/logger.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final logger = Logger();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  // Simulated user database (in production, use backend API)
  final Map<String, Map<String, dynamic>> _users = {};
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

      // Check if email already exists
      if (_users.containsKey(email)) {
        return {
          'success': false,
          'message': 'Email sudah terdaftar',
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

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Create user
      final user = User(
        id: _generateId(),
        email: email,
        name: name,
        phone: phone,
        createdAt: DateTime.now(),
      );

      // Store user (in production, store in backend)
      _users[email] = {
        'user': user,
        'password': password, // In production, hash this!
      };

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

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Check if user exists
      if (!_users.containsKey(email)) {
        return {
          'success': false,
          'message': 'Email tidak terdaftar',
          'user': null,
        };
      }

      // Verify password
      final storedPassword = _users[email]!['password'] as String;
      if (storedPassword != password) {
        return {
          'success': false,
          'message': 'Password salah',
          'user': null,
        };
      }

      // Get user
      final user = _users[email]!['user'] as User;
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
      await Future.delayed(const Duration(milliseconds: 500));
      _currentUser = null;
      logger.i('User logged out');
    } catch (e) {
      logger.e('Logout error: $e');
    }
  }

  // ===========================
  // 🔵 GET CURRENT USER
  // ===========================
  User? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  // ===========================
  // 🔵 HELPER METHODS
  // ===========================
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
