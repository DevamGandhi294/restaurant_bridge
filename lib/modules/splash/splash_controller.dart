import 'package:cafebridge/app/routes/app_routes.dart';
import 'package:cafebridge/data/services/firebase_service.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../constants/storage_keys.dart';

class SplashController extends GetxController {
  final _storage = GetStorage();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  @override
  void onReady() {
    super.onReady();
    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    // Show splash for at least 2.5 seconds
    await Future.delayed(const Duration(milliseconds: 2500));

    final String? restaurantId =
        _storage.read<String>(StorageKeys.restaurantId);

    if (restaurantId != null && restaurantId.isNotEmpty) {
      // Verify restaurant still exists (handles deleted/deactivated accounts)
      final bool exists =
          await _firebaseService.restaurantExists(restaurantId);
      if (exists) {
        Get.offAllNamed(AppRoutes.home);
        return;
      }
      // Stale cache — clear and fall through to login
      await _storage.remove(StorageKeys.restaurantId);
    }

    Get.offAllNamed(AppRoutes.login);
  }
}