import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../data/models/table_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/order_item_model.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/models/menu_model.dart';
import '../../../data/services/order_service.dart';
import '../../../core/constants/app_constants.dart';

class TableOrderController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final _box = GetStorage();

  // ── Route args ─────────────────────────────────────────────────────────────
  TableModel? table;
  RestaurantModel? restaurant;
  final RxBool _argsError = false.obs;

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

  // ── Menu State ─────────────────────────────────────────────────────────────
  final Rxn<MenuModel>         menu             = Rxn<MenuModel>();
  final RxString               selectedCatId    = ''.obs;
  final RxMap<String, int>     qty              = <String, int>{}.obs;
  final RxMap<String, String>  notes            = <String, String>{}.obs;
  StreamSubscription?          _menuSub;
  StreamSubscription?          _orderSub;
  Timer?                       _timer;

  // ── Menu Computed ──────────────────────────────────────────────────────────
  List<MenuCategoryModel> get categories => menu.value?.categories ?? [];
  List<MenuItemModel> get currentMenuItems {
    final m = menu.value;
    if (m == null || selectedCatId.isEmpty) return [];
    if (selectedCatId.value == '__all__') return m.items;
    return m.itemsByCategory(selectedCatId.value);
  }
  int getQty(String itemId) => qty[itemId] ?? 0;
  bool get hasSelection => qty.values.any((q) => q > 0);
  
  double get cartTotal {
    double t = 0;
    for (final e in qty.entries) {
      if (e.value > 0) {
        final item = _findItem(e.key);
        if (item != null) t += item.price * e.value;
      }
    }
    return t;
  }
  
  MenuItemModel? _findItem(String id) {
    try { return menu.value?.items.firstWhere((i) => i.itemId == id); }
    catch (_) { return null; }
  }

  // ── Original Computed ──────────────────────────────────────────────────────
  String get tableTitle {
    final t = table;
    if (t == null) return 'Table';
    final o = order.value;
    final num = t.tableNumber.toString().padLeft(2, '0');
    if (o != null && o.isMerged && o.mergedFromTables.isNotEmpty) {
      final others = o.mergedFromTables.map((n) => n.toString().padLeft(2, '0')).join('+');
      return 'Table $num+$others';
    }
    return 'Table ${t.tableNumber}';
  }

  Duration get elapsed {
    _tick.value;
    final since = table?.occupiedSince ?? order.value?.createdAt;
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
  double get total     => (order.value?.totalAmount ?? 0.0) + cartTotal;

  bool get canSendToKitchen =>
      (order.value != null && order.value!.status != AppConstants.served && order.value!.status != AppConstants.cancelled) || hasSelection;

  bool get canMarkServed => order.value?.status == AppConstants.ready;
  bool get canCancel => order.value != null && (order.value!.status == AppConstants.pending || order.value!.status == AppConstants.preparing);

  String get restaurantId => _box.read<String>('restaurant_id') ?? '';

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args == null || args['table'] == null) {
      // No valid arguments — show error and stop
      _argsError.value = true;
      isLoading.value = false;
      errorMsg.value = 'No table selected. Please go back and try again.';
      return;
    }
    table = args['table'] as TableModel;
    restaurant = args['restaurant'] as RestaurantModel? ??
        RestaurantModel(
          restaurantId: restaurantId, name: '', ownerName: '', phone: '', email: '',
          address: '', gstNumber: '', gstPercentage: 0, logoUrl: '', totalTables: 0,
          invoiceWithGst: false, ownerPassword: '', subscriptionPlan: 'free',
          subscriptionExpiry: DateTime.now(), createdAt: DateTime.now(),
        );

    final passedOrder = args['order'] as OrderModel?;
    if (passedOrder != null) {
      order.value = passedOrder;
      isLoading.value = false;
      _listenOrder(passedOrder.orderId);
    } else if (table!.currentOrderId != null) {
      _listenOrder(table!.currentOrderId!);
    } else {
      isLoading.value = false;
    }

    _listenMenu();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick.value++);
  }

  @override
  void onClose() {
    _orderSub?.cancel();
    _menuSub?.cancel();
    _timer?.cancel();
    chefMsgCtrl.dispose();
    super.onClose();
  }

  // ── Data streams ───────────────────────────────────────────────────────────
  void _listenOrder(String orderId) {
    _orderSub = FirebaseFirestore.instance
        .collection('orders').doc(orderId)
        .snapshots().listen((snap) {
      if (snap.exists) order.value = OrderModel.fromMap(snap.data()!, snap.id);
      isLoading.value = false;
    }, onError: (e) {
      errorMsg.value = 'Failed to load order: $e';
      isLoading.value = false;
    });
  }

  void _listenMenu() {
    _menuSub = FirebaseFirestore.instance
        .collection('menu').doc(restaurantId)
        .snapshots().listen((snap) {
      if (snap.exists) {
        menu.value = MenuModel.fromMap(snap.data()!, snap.id);
        if (selectedCatId.isEmpty) selectedCatId.value = '__all__';
      }
    });
  }

  // ── Menu Actions ───────────────────────────────────────────────────────────
  void selectCategory(String catId) => selectedCatId.value = catId;
  
  void increment(String itemId) {
    qty[itemId] = (qty[itemId] ?? 0) + 1;
    qty.refresh();
  }

  void decrement(String itemId) {
    final cur = qty[itemId] ?? 0;
    if (cur <= 1) {
      qty.remove(itemId);
      notes.remove(itemId);
    } else {
      qty[itemId] = cur - 1;
    }
    qty.refresh();
  }

  void setNote(String itemId, String note) {
    if (note.isEmpty) notes.remove(itemId);
    else notes[itemId] = note;
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  void goAddOrUpdate() {
    // Navigating to separate menu-select is no longer needed since it's combined!
  }

  Future<void> sendToKitchen() async {
    isSendingKitchen.value = true;
    try {
      if (hasSelection) {
        // Prepare new items
        final newItems = <OrderItemModel>[];
        for (final e in qty.entries) {
          if (e.value > 0) {
            final item = _findItem(e.key);
            if (item != null) {
              newItems.add(OrderItemModel(
                itemId: item.itemId, itemName: item.itemName,
                categoryName: _categoryName(item.categoryId),
                quantity: e.value, unitPrice: item.price,
                totalPrice: item.price * e.value,
                specialNote: notes[item.itemId] ?? '', status: 'pending',
              ));
            }
          }
        }

        if (order.value != null) {
          final merged = _mergeItems(order.value!.items, newItems);
          await _orderService.updateOrderItems(
            orderId: order.value!.orderId, items: merged, restaurant: restaurant!,
          );
          if (order.value!.status != AppConstants.pending) {
             await _orderService.updateOrderStatus(order.value!.orderId, AppConstants.pending);
          }
        } else {
          await _orderService.createOrder(restaurant: restaurant!, table: table!, items: newItems);
        }
        
        qty.clear();
        notes.clear();
        Get.snackbar('Sent!', 'Order sent to kitchen', snackPosition: SnackPosition.BOTTOM);
      } else if (order.value != null && order.value!.status != AppConstants.pending) {
        await _orderService.updateOrderStatus(order.value!.orderId, AppConstants.pending);
        Get.snackbar('Sent!', 'Order sent to kitchen', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSendingKitchen.value = false;
    }
  }

  String _categoryName(String catId) {
    try { return categories.firstWhere((c) => c.categoryId == catId).categoryName; }
    catch (_) { return ''; }
  }

  List<OrderItemModel> _mergeItems(List<OrderItemModel> existing, List<OrderItemModel> newItems) {
    final map = <String, OrderItemModel>{ for (final i in existing) i.itemId: i };
    for (final n in newItems) {
      if (map.containsKey(n.itemId)) {
        final old = map[n.itemId]!;
        final mergedQty = old.quantity + n.quantity;
        map[n.itemId] = OrderItemModel(
          itemId: old.itemId, itemName: old.itemName, categoryName: old.categoryName,
          quantity: mergedQty, unitPrice: old.unitPrice, totalPrice: old.unitPrice * mergedQty,
          specialNote: n.specialNote.isNotEmpty ? n.specialNote : old.specialNote, status: old.status,
        );
      } else {
        map[n.itemId] = n;
      }
    }
    return map.values.toList();
  }

  Future<void> markServed() async {
    if (order.value == null) return;
    final confirmed = await Get.dialog<bool>(_ConfirmDialog(title: 'Mark as Served?', body: 'Table ${table?.tableNumber ?? ""} will be freed.'));
    if (confirmed != true) return;

    isMarkingServed.value = true;
    try {
      await _orderService.serveOrder(order: order.value!, restaurantId: restaurantId);

      Get.back();
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isMarkingServed.value = false;
    }
  }

  Future<void> cancelOrder() async {
    if (order.value == null) return;
    final confirmed = await Get.dialog<bool>(_ConfirmDialog(title: 'Cancel Order?', body: 'This cannot be undone.', destructive: true));
    if (confirmed != true) return;

    isCancelling.value = true;
    try {
      await _orderService.cancelOrder(orderId: order.value!.orderId, tableId: table!.tableId);
      Get.back();
    } catch (e) {
      Get.snackbar('Error', '$e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isCancelling.value = false;
    }
  }

  Future<void> removeItem(OrderItemModel item) async {
    if (order.value == null) return;
    final updated = order.value!.items.where((i) => i.itemId != item.itemId).toList();
    try {
      await _orderService.updateOrderItems(orderId: order.value!.orderId, items: updated, restaurant: restaurant!);
    } catch (e) {
      Get.snackbar('Error', 'Could not remove item: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> sendChefMessage() async {
    final msg = chefMsgCtrl.text.trim();
    if (msg.isEmpty) return;
    isSendingChefMsg.value = true;
    try {
      await FirebaseFirestore.instance
          .collection('messages').add({
        'message': msg, 'from': 'waiter', 'waiter_id': _box.read<String>('userId') ?? '',
        'table_id': table?.tableId ?? '', 'table_number': table?.tableNumber ?? 0, 'order_id': order.value?.orderId,
        'timestamp': FieldValue.serverTimestamp(), 'read': false,
      });
      chefMsgCtrl.clear();
      Get.back();
      Get.snackbar('Sent', 'Message sent to chef', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Could not send: $e', snackPosition: SnackPosition.BOTTOM);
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