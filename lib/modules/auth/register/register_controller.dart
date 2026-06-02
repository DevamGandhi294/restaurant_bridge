import 'dart:io';
import 'package:cafebridge/app/routes/app_routes.dart';
import 'package:cafebridge/data/models/restaurant_model.dart';
import 'package:cafebridge/data/services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../constants/storage_keys.dart';

class RegisterController extends GetxController {
  // ── Form ──────────────────────────────────────────────────────────────────
  final formKey                  = GlobalKey<FormState>();
  final restaurantNameController = TextEditingController();
  final ownerNameController      = TextEditingController();
  final phoneController          = TextEditingController();
  final emailController          = TextEditingController();
  final passwordController       = TextEditingController();
  final confirmPasswordController= TextEditingController();
  final gstController            = TextEditingController();
  final addressController        = TextEditingController();

  // ── Reactive state ────────────────────────────────────────────────────────
  final RxBool   isLoading               = false.obs;
  final RxBool   obscurePassword         = true.obs;
  final RxBool   obscureConfirmPassword  = true.obs;
  final Rx<File?> logoFile               = Rx<File?>(null);
  final RxString logoUploadStatus        = ''.obs;

  // ── Dependencies ──────────────────────────────────────────────────────────
  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final _storage = GetStorage();
  final _picker  = ImagePicker();

  @override
  void onClose() {
    restaurantNameController.dispose();
    ownerNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    gstController.dispose();
    addressController.dispose();
    super.onClose();
  }

  void togglePassword()        => obscurePassword.toggle();
  void toggleConfirmPassword() => obscureConfirmPassword.toggle();

  // ── Logo picker ───────────────────────────────────────────────────────────
  Future<void> pickLogo() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
      );
      if (picked != null) logoFile.value = File(picked.path);
    } catch (_) {
      Get.snackbar(
        'Image Error',
        'Could not pick image. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  void removeLogo() => logoFile.value = null;

  // ── Register ──────────────────────────────────────────────────────────────
  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      // 1. Upload logo if selected
      String? logoUrl;
      if (logoFile.value != null) {
        logoUploadStatus.value = 'uploading';
        logoUrl = await _firebaseService.uploadRestaurantLogo(logoFile.value!);
        logoUploadStatus.value = (logoUrl != null) ? 'done' : 'error';
      }

      // 2. Create Firebase Auth user
      final String? uid = await _firebaseService.registerWithEmail(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      if (uid == null) {
        _showError('Failed to create account. Please try again.');
        return;
      }

      // 3. Build RestaurantModel
      final now = DateTime.now();
      final restaurant = RestaurantModel(
        restaurantId      : uid,
        name              : restaurantNameController.text.trim(),
        ownerName         : ownerNameController.text.trim(),
        phone             : phoneController.text.trim(),
        email             : emailController.text.trim(),
        address           : addressController.text.trim(),
        gstNumber         : gstController.text.trim(),
        gstPercentage     : 18.0,
        logoUrl           : logoUrl ?? '',
        totalTables       : 10,
        invoiceWithGst    : gstController.text.trim().isNotEmpty,
        ownerPassword     : '',
        subscriptionPlan  : 'free',
        subscriptionExpiry: now.add(const Duration(days: 30)),
        createdAt         : now,
      );

      // 4. Create Firestore document
      final String restaurantId = await _firebaseService.createRestaurant(
        uid        : uid,
        restaurant : restaurant,
      );

      // 5. Batch-create 10 default tables
      await _firebaseService.createDefaultTables(restaurantId, count: 10);

      // 6. Cache restaurant ID → triggers auto-login next launch
      await _storage.write(StorageKeys.restaurantId, restaurantId);

      // 7. Navigate home
      Get.offAllNamed(AppRoutes.home);
    } on Exception catch (e) {
      _showError(_parseFirebaseError(e.toString()));
    } finally {
      isLoading.value = false;
      logoUploadStatus.value = '';
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  void _showError(String message) {
    Get.snackbar(
      'Registration Failed',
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
    if (error.contains('email-already-in-use')) {
      return 'An account with this email already exists.';
    } else if (error.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    } else if (error.contains('network-request-failed')) {
      return 'No internet connection.';
    }
    return 'Something went wrong. Please try again.';
  }

  // ── Validators ────────────────────────────────────────────────────────────
  String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!GetUtils.isEmail(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Minimum 6 characters';
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != passwordController.text) return 'Passwords do not match';
    return null;
  }

  String? validateGST(String? value) {
    if (value == null || value.trim().isEmpty) return null; // Optional
    if (!RegExp(
            r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$')
        .hasMatch(value.trim().toUpperCase())) {
      return 'Enter a valid 15-character GST number';
    }
    return null;
  }
}