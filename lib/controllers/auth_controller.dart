import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final authService = AuthService();

  // Reactive variables
  final currentUser = Rx<User?>(null);
  final isLoading = RxBool(false);
  final errorMessage = RxString('');
  final successMessage = RxString('');
  final isLoggedIn = RxBool(false);
  final hidePassword = RxBool(true);
  final hideConfirmPassword = RxBool(true);

  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Check if user is already logged in
    _checkLoginStatus();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  // ===========================
  // 🔵 SIGNUP
  // ===========================
  Future<void> signup() async {
    try {
      // Validate
      if (!_validateSignup()) return;

      isLoading.value = true;
      errorMessage.value = '';
      successMessage.value = '';

      final result = await authService.signup(
        email: emailController.text.trim(),
        password: passwordController.text,
        name: nameController.text.trim(),
        phone: phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
      );

      if (result['success']) {
        successMessage.value = 'Pendaftaran berhasil! Silahkan login dengan email dan password Anda.';
        
        // Clear form
        _clearForm();

        // Navigate to login page (NOT auto-login)
        Get.offAllNamed('/login');
      } else {
        errorMessage.value = result['message'];
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // 🔵 LOGIN
  // ===========================
  Future<void> login() async {
    try {
      // Validate
      if (!_validateLogin()) return;

      isLoading.value = true;
      errorMessage.value = '';
      successMessage.value = '';

      final result = await authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (result['success']) {
        successMessage.value = result['message'];
        currentUser.value = result['user'];
        isLoggedIn.value = true;

        // Clear form
        _clearForm();

        // Navigate to home
        Get.offAllNamed('/home');
      } else {
        errorMessage.value = result['message'];
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // 🔵 LOGOUT
  // ===========================
  Future<void> logout() async {
    try {
      isLoading.value = true;
      await authService.logout();
      currentUser.value = null;
      isLoggedIn.value = false;
      _clearForm();
      Get.offAllNamed('/login');
    } catch (e) {
      errorMessage.value = 'Logout error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // 🔵 TOGGLE PASSWORD VISIBILITY
  // ===========================
  void togglePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    hideConfirmPassword.value = !hideConfirmPassword.value;
  }

  // ===========================
  // 🔵 VALIDATION
  // ===========================
  bool _validateLogin() {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      errorMessage.value = 'Email dan password harus diisi';
      return false;
    }
    return true;
  }

  bool _validateSignup() {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        nameController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      errorMessage.value = 'Semua field harus diisi';
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      errorMessage.value = 'Password tidak cocok';
      return false;
    }

    if (passwordController.text.length < 6) {
      errorMessage.value = 'Password minimal 6 karakter';
      return false;
    }

    return true;
  }

  // ===========================
  // 🔵 HELPER METHODS
  // ===========================
  void _clearForm() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    nameController.clear();
    phoneController.clear();
  }

  void _checkLoginStatus() {
    currentUser.value = authService.currentUser;
    isLoggedIn.value = authService.isLoggedIn;
    // Check Supabase session
    authService.checkLoginStatus();
  }
}
