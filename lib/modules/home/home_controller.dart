import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/models/table_model.dart';
import '../../data/services/firebase_service.dart';

class HomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GetStorage _storage = GetStorage();

  // ── Restaurant Info ────────────────────────────────────────────────────────
  final restaurantId = ''.obs;
  final restaurantName = 'Cafe Bridge'.obs;
  final restaurantLogoUrl = ''.obs;

  // ── Table Counts ───────────────────────────────────────────────────────────
  final totalTables = 0.obs;
  final occupiedTables = 0.obs;
  final freeTables = 0.obs;

  // ── Order Counts ───────────────────────────────────────────────────────────
  final pendingOrders = 0.obs;
  final preparingOrders = 0.obs;
  final readyOrders = 0.obs;
  final servedToday = 0.obs;

  // ── UI State ───────────────────────────────────────────────────────────────
  final isLoadingRestaurant = true.obs;
  final isConnected = true.obs;
  final selectedIndex = 0.obs;

  // ── Stream Subscriptions ───────────────────────────────────────────────────
  StreamSubscription? _tablesSubscription;
  StreamSubscription<QuerySnapshot>? _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    _loadRestaurantId();
  }

  @override
  void onClose() {
    _tablesSubscription?.cancel();
    _ordersSubscription?.cancel();
    super.onClose();
  }

  // ── Load restaurant_id from GetStorage (never from anywhere else) ──────────
  void _loadRestaurantId() {
    final storedId = _storage.read<String>('restaurant_id') ?? '';
    if (storedId.isEmpty) {
      isLoadingRestaurant.value = false;
      Get.snackbar(
        'Session Error',
        'Restaurant ID not found. Please log in again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    restaurantId.value = storedId;
    _fetchRestaurantDetails();
    _startTableStream();
    _startOrderStream();
  }

  // ── Fetch restaurant name + logo ───────────────────────────────────────────
  Future<void> _fetchRestaurantDetails() async {
    try {
      final doc = await _firestore
          .collection('restaurants')
          .doc(restaurantId.value)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        restaurantName.value = data['name'] as String? ?? 'Cafe Bridge';
        restaurantLogoUrl.value = data['logo_url'] as String? ?? '';
      }
    } catch (_) {
      // keep defaults
    } finally {
      isLoadingRestaurant.value = false;
    }
  }

  // ── Real-time: Tables ──────────────────────────────────────────────────────
  void _startTableStream() {
    final firebaseService = Get.find<FirebaseService>();
    _tablesSubscription = firebaseService.tablesStream(restaurantId.value).listen(
      (tables) {
        isConnected.value = true;
        totalTables.value = tables.length;
        occupiedTables.value = tables.where((t) => t.isOccupied).length;
        freeTables.value = totalTables.value - occupiedTables.value;
      },
      onError: (_) => isConnected.value = false,
    );
  }

  // ── Real-time: Orders ──────────────────────────────────────────────────────
  void _startOrderStream() {
    final startTs = Timestamp.fromDate(() {
      final n = DateTime.now();
      return DateTime(n.year, n.month, n.day);
    }());

    _ordersSubscription = _firestore
        .collection('restaurants')
        .doc(restaurantId.value)
        .collection('orders')
        .snapshots()
        .listen(
      (snapshot) {
        isConnected.value = true;
        final docs = snapshot.docs;
        pendingOrders.value = docs
            .where((d) => (d.data()['status'] as String?) == 'pending')
            .length;
        preparingOrders.value = docs
            .where((d) => (d.data()['status'] as String?) == 'preparing')
            .length;
        readyOrders.value = docs
            .where((d) => (d.data()['status'] as String?) == 'ready')
            .length;
        servedToday.value = docs.where((d) {
          final data = d.data();
          final status = data['status'] as String?;
          final ts = data['served_at'] as Timestamp?;
          return status == 'served' &&
              ts != null &&
              ts.compareTo(startTs) >= 0;
        }).length;
      },
      onError: (_) => isConnected.value = false,
    );
  }

  void changeTab(int index) {
    selectedIndex.value = index;
    switch (index) {
      case 0:
        // already on home
        break;
      case 1:
        Get.toNamed('/waiter/tables');
        break;
      case 2:
        Get.toNamed('/chef');
        break;
      case 3:
        Get.toNamed('/profile');
        break;
    }
  }

  void goToWaiterPage() => Get.toNamed('/waiter/tables');
  void goToChefPage() => Get.toNamed('/chef');
}