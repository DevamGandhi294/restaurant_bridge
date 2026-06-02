import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../data/models/table_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/order_item_model.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/services/order_service.dart';
import '../../../core/constants/app_constants.dart';

class TableOrderController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final _box = GetStorage();

  // ── Route args ─────────────────────────────────────────────────────────────
  late TableModel     table;
  late RestaurantModel restaurant;

  // ── State ──────────────────────────────────────────────────────────────────
  final Rxn<OrderModel> order      = Rxn<OrderModel>();
  final RxBool isLoading           = true.obs;
  final RxString errorMsg          = ''.obs;
  final RxInt  _tick               = 0.obs; // drives elapsed label

  // Action flags
  final RxBool isSendingKitchen    = false.obs;
  final RxBool isMarkingServed     = false.obs;
  final RxBool isCancelling        = false.obs;

  // Chef msg sheet
  final RxBool isSendingChefMsg    = false.obs;
  final TextEditingController chefMsgCtrl = TextEditingController();

  StreamSubscription? _orderSub;
  Timer? _timer;

  // ── Computed ───────────────────────────────────────────────────────────────
  String get tableTitle {
    final o = order.value;
    final num = table.tableNumber.toString().padLeft(2, '0');
    if (o != null && o.isMerged && o.mergedFromTables.isNotEmpty) {
      final others = o.mergedFromTables
          .map((n) => n.toString().padLeft(2, '0'))
          .join('+');
      return 'Table $num+$others';
    }
    return 'Table ${table.tableNumber}';
  }

  Duration get elapsed {
    _tick.value; // reactive dependency
    final since = table.occupiedSince ?? order.value?.createdAt;
    if (since == null) return Duration.zero;
    return DateTime.now().difference(since);
  }

  String get elapsedLabel {
    final d = elapsed;
    if (d.inHours >= 1) return '${d.inHours}h ${d.inMinutes % 60}m';
    return '${d.inMinutes}m ago';
  }

  double get subtotal  => order.value?.subtotal   ?? 0.0;
  double get gstAmount => order.value?.gstAmount  ?? 0.0;
  double get total     => order.value?.totalAmount ?? 0.0;

  bool get canSendToKitchen =>
      order.value != null && order.value!.status != AppConstants.served &&
      order.value!.status != AppConstants.cancelled;

  bool get canMarkServed =>
      order.value?.status == AppConstants.ready;

  bool get canCancel =>
      order.value != null &&
      (order.value!.status == AppConstants.pending ||
       order.value!.status == AppConstants.preparing);

  String get restaurantId => _box.read<String>('restaurantId') ?? '';

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    table      = args['table']      as TableModel;
    restaurant = args['restaurant'] as RestaurantModel? ??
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

    final passedOrder = args['order'] as OrderModel?;
    if (passedOrder != null) {
      order.value = passedOrder;
      isLoading.value = false;
      _listenOrder(passedOrder.orderId);
    } else if (table.currentOrderId != null) {
      _listenOrder(table.currentOrderId!);
    } else {
      isLoading.value = false;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick.value++);
  }

  @override
  void onClose() {
    _orderSub?.cancel();
    _timer?.cancel();
    chefMsgCtrl.dispose();
    super.onClose();
  }

  // ── Order stream ───────────────────────────────────────────────────────────
  void _listenOrder(String orderId) {
    _orderSub = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(restaurantId)
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .listen((snap) {
      if (snap.exists) {
        order.value = OrderModel.fromMap(snap.data()!, snap.id);
      }
      isLoading.value = false;
    }, onError: (e) {
      errorMsg.value = 'Failed to load order: $e';
      isLoading.value = false;
    });
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  /// Navigate to menu-select in "update" mode (appends to existing order)
  void goAddOrUpdate() {
    Get.toNamed('/waiter/menu-select', arguments: {
      'table':      table,
      'order':      order.value,
      'restaurant': restaurant,
    });
  }

  /// Send to kitchen — status → pending
  Future<void> sendToKitchen() async {
    if (order.value == null) return;
    isSendingKitchen.value = true;
    try {
      await _orderService.updateOrderStatus(
          order.value!.orderId, AppConstants.pending);
      Get.snackbar('Sent!', 'Order sent to kitchen',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSendingKitchen.value = false;
    }
  }

  /// Mark served — frees the table via OrderService
  Future<void> markServed() async {
    if (order.value == null) return;
    final confirmed = await Get.dialog<bool>(_ConfirmDialog(
      title: 'Mark as Served?',
      body: 'Table ${table.tableNumber} will be freed.',
    ));
    if (confirmed != true) return;

    isMarkingServed.value = true;
    try {
      await _orderService.serveOrder(
        order: order.value!,
        restaurantId: restaurantId,
      );
      Get.back();
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isMarkingServed.value = false;
    }
  }

  /// Cancel order — frees the table via OrderService
  Future<void> cancelOrder() async {
    if (order.value == null) return;
    final confirmed = await Get.dialog<bool>(_ConfirmDialog(
      title: 'Cancel Order?',
      body: 'This cannot be undone.',
      destructive: true,
    ));
    if (confirmed != true) return;

    isCancelling.value = true;
    try {
      await _orderService.cancelOrder(
        orderId: order.value!.orderId,
        tableId: table.tableId,
      );
      Get.back();
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isCancelling.value = false;
    }
  }

  /// Remove a single item; recalculates totals via updateOrderItems
  Future<void> removeItem(OrderItemModel item) async {
    if (order.value == null) return;
    final updated = order.value!.items
        .where((i) => i.itemId != item.itemId)
        .toList();
    try {
      await _orderService.updateOrderItems(
        orderId: order.value!.orderId,
        items: updated,
        restaurant: restaurant,
      );
    } catch (e) {
      Get.snackbar('Error', 'Could not remove item: $e',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  // ── Chef message ───────────────────────────────────────────────────────────
  Future<void> sendChefMessage() async {
    final msg = chefMsgCtrl.text.trim();
    if (msg.isEmpty) return;
    isSendingChefMsg.value = true;
    try {
      await FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .collection('chef_messages')
          .add({
        'message': msg,
        'from': 'waiter',
        'waiter_id': _box.read<String>('userId') ?? '',
        'table_id': table.tableId,
        'table_number': table.tableNumber,
        'order_id': order.value?.orderId,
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
      isSendingChefMsg.value = false;
    }
  }

  String fmt(double v) => '₹${v.toStringAsFixed(2)}';
}

// ── Reusable confirm dialog ───────────────────────────────────────────────────
class _ConfirmDialog extends StatelessWidget {
  final String title;
  final String body;
  final bool destructive;
  const _ConfirmDialog({
    required this.title,
    required this.body,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () => Get.back(result: true),
          style: destructive
              ? ElevatedButton.styleFrom(backgroundColor: Colors.red)
              : null,
          child: Text('Confirm',
              style: TextStyle(
                  color: destructive ? Colors.white : null)),
        ),
      ],
    );
  }
}