import 'package:cafebridge/app/routes/app_routes.dart';
import 'package:cafebridge/data/services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../constants/storage_keys.dart';

class LoginController extends GetxController {
  // ── Form ──────────────────────────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final emailOrPhoneController = TextEditingController();
  final passwordController     = TextEditingController();

  // ── State ─────────────────────────────────────────────────────────────────
  final RxBool isLoading        = false.obs;
  final RxBool obscurePassword  = true.obs;
  final RxBool rememberMe       = false.obs;

  // ── Dependencies ──────────────────────────────────────────────────────────
  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final _storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    // Pre-fill if "remember me" was saved previously
    final saved = _storage.read<String>(StorageKeys.savedEmail);
    if (saved != null) {
      emailOrPhoneController.text = saved;
      rememberMe.value = true;
    }
  }

  @override
  void onClose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePassword()    => obscurePassword.toggle();
  void toggleRememberMe()  => rememberMe.toggle();

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      final String input    = emailOrPhoneController.text.trim();
      final String password = passwordController.text.trim();

      // Resolve phone → email if needed
      String email = input;
      if (!input.contains('@')) {
        final String? resolved =
            await _firebaseService.getEmailByPhone(input);
        if (resolved == null) {
          _showError('No account found for this phone number.');
          return;
        }
        email = resolved;
      }

      final String? restaurantId =
          await _firebaseService.signInWithEmail(email, password);

      if (restaurantId == null) {
        _showError('Invalid credentials. Please try again.');
        return;
      }

      // Save credentials if "remember me" is on
      if (rememberMe.value) {
        await _storage.write(StorageKeys.savedEmail, input);
      } else {
        await _storage.remove(StorageKeys.savedEmail);
      }

      // Persist restaurant ID for auto-login
      await _storage.write(StorageKeys.restaurantId, restaurantId);

      Get.offAllNamed(AppRoutes.home);
    } on Exception catch (e) {
      _showError(_parseFirebaseError(e.toString()));
    } finally {
      isLoading.value = false;
    }
  }

  // ── Forgot Password ────────────────────────────────────────────────────────
  void forgotPassword() {
    Get.snackbar(
      'Forgot Password',
      'Please contact support at support@cafebridge.app',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1A1A1A),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.support_agent_rounded, color: Colors.white70),
    );
  }

  void navigateToRegister() => Get.toNamed(AppRoutes.register);

  // ── Helpers ────────────────────────────────────────────────────────────────
  void _showError(String message) {
    Get.snackbar(
      'Login Failed',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFD32F2F),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
    );
  }

  String _parseFirebaseError(String error) {
    if (error.contains('user-not-found') ||
        error.contains('wrong-password') ||
        error.contains('invalid-credential')) {
      return 'Incorrect email or password.';
    } else if (error.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    } else if (error.contains('network-request-failed')) {
      return 'No internet connection.';
    }
    return 'Something went wrong. Please try again.';
  }

  // ── Validators ─────────────────────────────────────────────────────────────
  String? validateEmailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email or phone is required';
    }
    final trimmed = value.trim();
    final isEmail = trimmed.contains('@');
    final isPhone = RegExp(r'^\+?[0-9]{10,15}$').hasMatch(trimmed);
    if (!isEmail && !isPhone) return 'Enter a valid email or phone number';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Minimum 6 characters';
    return null;
  }
}