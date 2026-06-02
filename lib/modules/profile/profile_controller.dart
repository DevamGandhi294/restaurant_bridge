import 'dart:async';
import 'package:cafebridge/data/models/restaurant_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // adjust path to your project

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GetStorage _box = GetStorage();

  // ─── Restaurant ────────────────────────────────────────────────────────────
  final Rxn<RestaurantModel> restaurant = Rxn<RestaurantModel>();
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;

  // ─── Password / Lockout ────────────────────────────────────────────────────
  final RxInt wrongAttempts = 0.obs;
  final RxBool isLocked = false.obs;
  final RxInt lockSecondsRemaining = 0.obs;
  Timer? _lockTimer;

  static const int _maxAttempts = 3;
  static const int _lockDurationSeconds = 30;

  // ─── Text Controllers ──────────────────────────────────────────────────────
  final TextEditingController passwordController = TextEditingController();
  final RxBool obscurePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadRestaurantData();
  }

  @override
  void onClose() {
    _lockTimer?.cancel();
    passwordController.dispose();
    super.onClose();
  }

  // ─── Load ──────────────────────────────────────────────────────────────────
  Future<void> loadRestaurantData() async {
    try {
      isLoading.value = true;
      hasError.value = false;

      final String? restaurantId = _box.read<String>('restaurant_id');
      if (restaurantId == null || restaurantId.isEmpty) {
        _showError('Restaurant ID not found. Please login again.');
        hasError.value = true;
        return;
      }

      final DocumentSnapshot doc = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .get();

      if (!doc.exists || doc.data() == null) {
        _showError('Restaurant data not found.');
        hasError.value = true;
        return;
      }

      restaurant.value = RestaurantModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      hasError.value = true;
      _showError('Failed to load profile: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Formatted Getters ─────────────────────────────────────────────────────
  String get formattedExpiry {
    final dt = restaurant.value?.subscriptionExpiry;
    if (dt == null) return 'N/A';
    final months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month]} ${dt.day}, ${dt.year}';
  }

  String get formattedRegistration {
    final dt = restaurant.value?.createdAt;
    if (dt == null) return 'N/A';
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[dt.month]} ${dt.day}, ${dt.year}';
  }

  /// Days remaining until subscription expires
  int get daysUntilExpiry {
    final dt = restaurant.value?.subscriptionExpiry;
    if (dt == null) return 0;
    return dt.difference(DateTime.now()).inDays;
  }

  String get planDisplayName {
    final plan = restaurant.value?.subscriptionPlan ?? 'free';
    switch (plan.toLowerCase()) {
      case 'pro_enterprise':
      case 'pro-enterprise':
        return 'Pro Enterprise Plan';
      case 'pro':
        return 'Pro Plan';
      case 'basic':
        return 'Basic Plan';
      default:
        return '${plan[0].toUpperCase()}${plan.substring(1)} Plan';
    }
  }

  // ─── Password Verification ─────────────────────────────────────────────────
  bool verifyPassword(String entered) {
    if (isLocked.value) return false;

    final String stored = restaurant.value?.ownerPassword ?? '';
    if (entered.trim() == stored.trim() && stored.isNotEmpty) {
      wrongAttempts.value = 0;
      return true;
    }

    wrongAttempts.value++;
    if (wrongAttempts.value >= _maxAttempts) {
      _startLockout();
    }
    return false;
  }

  void _startLockout() {
    isLocked.value = true;
    lockSecondsRemaining.value = _lockDurationSeconds;
    _lockTimer?.cancel();
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      lockSecondsRemaining.value--;
      if (lockSecondsRemaining.value <= 0) {
        isLocked.value = false;
        wrongAttempts.value = 0;
        timer.cancel();
      }
    });
  }

  void resetPasswordState() {
    passwordController.clear();
    obscurePassword.value = true;
  }

  int get attemptsRemaining => _maxAttempts - wrongAttempts.value;

  // ─── Navigation ────────────────────────────────────────────────────────────
  void onRevenueSettingsTap() {
    _showPasswordDialog(
      onSuccess: () => Get.toNamed('/owner/revenue'),
    );
  }

  void onMenuManagementTap() {
    _showPasswordDialog(
      onSuccess: () => Get.toNamed('/owner/menu'),
    );
  }

  void onTableManagementTap() {
    _showPasswordDialog(
      onSuccess: () => Get.toNamed('/owner/tables'),
    );
  }

  void _showPasswordDialog({required VoidCallback onSuccess}) {
    resetPasswordState();
    Get.dialog(
      PasswordDialog(controller: this, onSuccess: onSuccess),
      barrierDismissible: !isLocked.value,
    );
  }

  // ─── Subscription (MVP placeholder) ───────────────────────────────────────
  void onManageSubscription() {
    Get.snackbar(
      'Coming Soon',
      'Subscription management will be available in the next update.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFB85C2A),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  // ─── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        content: const Text(
          'You will be signed out from all devices. Continue?',
          style: TextStyle(color: Color(0xFF666666), fontSize: 14),
        ),
        actionsPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF888888))),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB85C2A),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Sign Out',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _box.erase();
      Get.offAllNamed('/login');
    }
  }

  // ─── Edit Profile ──────────────────────────────────────────────────────────
  void onEditProfile() {
    Get.toNamed('/edit-profile');
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────
  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Password Dialog
// ════════════════════════════════════════════════════════════════════════════

class PasswordDialog extends StatelessWidget {
  final ProfileController controller;
  final VoidCallback onSuccess;

  const PasswordDialog({
    super.key,
    required this.controller,
    required this.onSuccess,
  });

  static const Color _brown = Color(0xFFB85C2A);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon + Title
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EDE4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.lock_outline_rounded,
                      color: _brown, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verification Required',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Enter your access PIN to continue',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF888888)),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // PIN field or locked state
            Obx(() {
              if (controller.isLocked.value) {
                return _buildLockedState();
              }
              return _buildPinField();
            }),

            // Attempt hint
            Obx(() {
              if (controller.wrongAttempts.value > 0 &&
                  !controller.isLocked.value) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          size: 14, color: Colors.orange.shade600),
                      const SizedBox(width: 5),
                      Text(
                        '${controller.attemptsRemaining} attempt(s) remaining',
                        style: TextStyle(
                            fontSize: 12, color: Colors.orange.shade700),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            const SizedBox(height: 22),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side:
                          const BorderSide(color: Color(0xFFE0D8D0)),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(color: Color(0xFF666666))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(() => ElevatedButton(
                        onPressed:
                            controller.isLocked.value ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brown,
                          disabledBackgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text('Verify',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPinField() {
    return Obx(() => TextField(
          controller: controller.passwordController,
          obscureText: controller.obscurePassword.value,
          keyboardType: TextInputType.number,
          maxLength: 6,
          autofocus: true,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            letterSpacing: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A),
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '· · · ·',
            hintStyle: const TextStyle(
              letterSpacing: 10,
              fontSize: 20,
              color: Color(0xFFBBBBBB),
            ),
            filled: true,
            fillColor: const Color(0xFFF9F5F1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
                  const BorderSide(color: Color(0xFFB85C2A), width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            suffixIcon: IconButton(
              icon: Icon(
                controller.obscurePassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
                color: const Color(0xFF999999),
              ),
              onPressed: () => controller.obscurePassword.toggle(),
            ),
          ),
          onSubmitted: (_) => _submit(),
        ));
  }

  Widget _buildLockedState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Column(
        children: [
          Icon(Icons.lock_clock_outlined,
              color: Colors.red.shade400, size: 28),
          const SizedBox(height: 6),
          Obx(() => Text(
                'Locked — ${controller.lockSecondsRemaining.value}s',
                style: TextStyle(
                  color: Colors.red.shade600,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              )),
          const SizedBox(height: 4),
          Text(
            'Too many wrong attempts',
            style: TextStyle(fontSize: 12, color: Colors.red.shade400),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final String entered = controller.passwordController.text.trim();
    if (entered.isEmpty) {
      Get.snackbar('Required', 'Please enter your PIN.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12);
      return;
    }

    if (controller.verifyPassword(entered)) {
      Get.back();
      Future.delayed(const Duration(milliseconds: 200), () {
        onSuccess();
      });
    } else if (controller.isLocked.value) {
      Get.snackbar(
        'Account Locked',
        'Too many attempts. Wait ${controller.lockSecondsRemaining.value}s.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      controller.passwordController.clear();
    } else {
      Get.snackbar(
        'Incorrect PIN',
        'The PIN you entered is incorrect.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: Colors.white),
      );
      controller.passwordController.clear();
    }
  }
}