import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../data/models/table_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/services/order_service.dart';
import '../../../data/services/firebase_service.dart';
import '../../../app/routes/app_routes.dart';

class TableListController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final _box = GetStorage();

  // ── Observables ────────────────────────────────────────────────────────────
  final RxList<TableModel> allTables      = <TableModel>[].obs;
  final RxList<String>     floorFilters   = <String>[].obs; // dynamic floors
  final RxString           selectedFloor  = 'All Tables'.obs;
  final RxMap<String, OrderModel> activeOrders = <String, OrderModel>{}.obs;
  final RxBool  isLoading = true.obs;
  final RxString errorMsg = ''.obs;

  // Merge mode
  final Rxn<TableModel>  mergeSource   = Rxn<TableModel>();
  final RxBool           isMergeMode   = false.obs;

  // Chef message
  final RxBool isSendingMsg = false.obs;
  final TextEditingController chefMsgCtrl = TextEditingController();

  StreamSubscription? _tablesSub;
  StreamSubscription? _ordersSub;

  // ── Computed ───────────────────────────────────────────────────────────────
  String get restaurantId => _box.read<String>('restaurant_id') ?? '';
  RestaurantModel get restaurant => _box.read<RestaurantModel>('restaurant') ??
      RestaurantModel(
        restaurantId: restaurantId,
        name: '',
        ownerName: '',
        phone: '',
        email: '',
        address: '',
        gstNumber: '',
        gstPercentage: 0,
        logoUrl: '',
        totalTables: 0,
        invoiceWithGst: false,
        ownerPassword: '',
        subscriptionPlan: 'free',
        subscriptionExpiry: DateTime.now(),
        createdAt: DateTime.now(),
      );

  List<TableModel> get filteredTables {
    if (selectedFloor.value == 'All Tables') return allTables;
    return allTables
        .where((t) => t.floor == selectedFloor.value)
        .toList();
  }

  bool tableIsOccupied(TableModel t) => t.isOccupied;

  OrderModel? orderFor(TableModel t) =>
      t.currentOrderId != null ? activeOrders[t.currentOrderId] : null;

  int itemCount(TableModel t) {
    final o = orderFor(t);
    if (o == null) return 0;
    int total = 0;
    for (final item in o.items) {
      total += item.quantity;
    }
    return total;
  }

  String timeAgo(TableModel t) {
    final since = t.occupiedSince;
    if (since == null) return '';
    final diff = DateTime.now().difference(since);
    if (diff.inHours >= 1) return '${diff.inHours}h ${diff.inMinutes % 60}m ago';
    return '${diff.inMinutes}m ago';
  }

  /// E.g. "05" or "05+06" if merged
  String tableLabel(TableModel t) {
    final num = t.tableNumber.toString().padLeft(2, '0');
    if (t.isMerged && t.mergedWithTables.isNotEmpty) {
      final others = t.mergedWithTables
          .map((n) => n.toString().padLeft(2, '0'))
          .join('+');
      return '$num+$others';
    }
    return num;
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _listenTables();
    _listenOrders();
  }

  @override
  void onClose() {
    _tablesSub?.cancel();
    _ordersSub?.cancel();
    chefMsgCtrl.dispose();
    super.onClose();
  }

  // ── Streams ────────────────────────────────────────────────────────────────
  void _listenTables() {
    if (restaurantId.isEmpty) {
      errorMsg.value = 'Restaurant not configured.';
      isLoading.value = false;
      return;
    }
    _tablesSub = _firebaseService.tablesStream(restaurantId).listen((tables) {
      allTables.value = tables;

      // Build dynamic floor filter list
      final floors = <String>{'All Tables'};
      for (final t in tables) {
        if (t.floor != null && t.floor!.isNotEmpty) floors.add(t.floor!);
      }
      floorFilters.value = floors.toList();
      isLoading.value = false;
    }, onError: (e) {
      errorMsg.value = 'Failed to load tables: $e';
      isLoading.value = false;
    });
  }

  void _listenOrders() {
    if (restaurantId.isEmpty) return;
    _ordersSub = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(restaurantId)
        .collection('orders')
        .where('status', whereIn: ['pending', 'preparing', 'ready'])
        .snapshots()
        .listen((snap) {
      final map = <String, OrderModel>{};
      for (final d in snap.docs) {
        final o = OrderModel.fromMap(d.data(), d.id);
        map[o.orderId] = o;
      }
      activeOrders.value = map;
    });
  }

  // ── Floor filter ───────────────────────────────────────────────────────────
  void selectFloor(String floor) => selectedFloor.value = floor;

  // ── Navigation ─────────────────────────────────────────────────────────────
  void onTableTap(TableModel table) {
    if (isMergeMode.value) {
      _completeMerge(table);
      return;
    }
    Get.toNamed(AppRoutes.waiterTableOrder, arguments: {
      'table': table,
      'order': orderFor(table),
      'restaurant': restaurant,
    });
  }

  void onTableLongPress(TableModel table) {
    if (!table.isOccupied) return;
    mergeSource.value = table;
    isMergeMode.value = true;
    Get.snackbar(
      'Merge Mode Active',
      'Tap the PRIMARY table to merge T${table.tableNumber} into it',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
      backgroundColor: Colors.orange.shade100,
    );
  }

  void cancelMerge() {
    mergeSource.value = null;
    isMergeMode.value = false;
  }

  Future<void> _completeMerge(TableModel target) async {
    final src = mergeSource.value;
    if (src == null || src.tableId == target.tableId) {
      cancelMerge();
      return;
    }
    if (!target.isOccupied) {
      Get.snackbar('Invalid', 'Target table must be occupied',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final primaryOrder = orderFor(target);
    if (primaryOrder == null) {
      Get.snackbar('Error', 'No active order on target table',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      await _orderService.mergeTables(
        primaryOrder: primaryOrder,
        secondaryTable: src,
        restaurant: restaurant,
      );
      cancelMerge();
      Get.snackbar(
        'Merged!',
        'T${src.tableNumber} merged into T${target.tableNumber}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Merge failed: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  // ── Chef message ───────────────────────────────────────────────────────────
  Future<void> sendChefMessage() async {
    final msg = chefMsgCtrl.text.trim();
    if (msg.isEmpty) return;
    isSendingMsg.value = true;
    try {
      await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .collection('chef_messages')
          .add({
        'message': msg,
        'from': 'waiter',
        'waiter_id': _box.read<String>('userId') ?? '',
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });
      chefMsgCtrl.clear();
      Get.back();
      Get.snackbar('Sent', 'Message sent to chef',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Could not send: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSendingMsg.value = false;
    }
  }
}