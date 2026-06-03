import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../data/models/menu_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/order_item_model.dart';
import '../../../data/models/table_model.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/services/order_service.dart';

class MenuSelectController extends GetxController {
  final OrderService _orderService = Get.find<OrderService>();
  final _box = GetStorage();

  // ── Route args ─────────────────────────────────────────────────────────────
  late TableModel      table;
  late RestaurantModel restaurant;
  OrderModel?          existingOrder; // null → create new order

  // ── State ──────────────────────────────────────────────────────────────────
  final Rxn<MenuModel>         menu             = Rxn<MenuModel>();
  final RxBool                 isLoadingMenu    = true.obs;
  final RxString               errorMsg         = ''.obs;
  final RxString               selectedCatId    = ''.obs;

  /// itemId → quantity chosen this session
  final RxMap<String, int>     qty              = <String, int>{}.obs;

  /// itemId → special note
  final RxMap<String, String>  notes            = <String, String>{}.obs;

  final RxBool                 isConfirming     = false.obs;

  StreamSubscription?          _menuSub;

  // ── Computed ───────────────────────────────────────────────────────────────
  String get restaurantId => _box.read<String>('restaurant_id') ?? '';

  List<MenuCategoryModel> get categories => menu.value?.categories ?? [];

  List<MenuItemModel> get currentItems {
    final m = menu.value;
    if (m == null || selectedCatId.isEmpty) return [];
    // "All Items" pseudo-category shows everything
    if (selectedCatId.value == '__all__') return m.items;
    return m.itemsByCategory(selectedCatId.value);
  }

  int getQty(String itemId) => qty[itemId] ?? 0;

  bool get hasSelection => qty.values.any((q) => q > 0);

  int get totalItemCount =>
      qty.values.fold(0, (s, q) => s + q);

  double get totalPrice {
    double t = 0;
    for (final e in qty.entries) {
      if (e.value > 0) {
        final item = _findItem(e.key);
        if (item != null) t += item.price * e.value;
      }
    }
    return t;
  }

  List<_CartRow> get cartRows {
    final rows = <_CartRow>[];
    for (final e in qty.entries) {
      if (e.value > 0) {
        final item = _findItem(e.key);
        if (item != null) {
          rows.add(_CartRow(
            itemId:   item.itemId,
            name:     item.itemName,
            qty:      e.value,
            price:    item.price,
            note:     notes[item.itemId] ?? '',
            category: item.categoryId,
          ));
        }
      }
    }
    return rows;
  }

  MenuItemModel? _findItem(String id) {
    final m = menu.value;
    if (m == null) return null;
    try {
      return m.items.firstWhere((i) => i.itemId == id);
    } catch (_) {
      return null;
    }
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    table         = args['table']      as TableModel;
    restaurant    = args['restaurant'] as RestaurantModel? ??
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
    existingOrder = args['order'] as OrderModel?;
    _listenMenu();
  }

  @override
  void onClose() {
    _menuSub?.cancel();
    super.onClose();
  }

  // ── Menu stream ────────────────────────────────────────────────────────────
  void _listenMenu() {
    _menuSub = FirebaseFirestore.instance
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .doc('menu') // single doc holding categories + items arrays
        .snapshots()
        .listen((snap) {
      if (snap.exists) {
        final m = MenuModel.fromMap(snap.data()!, snap.id);
        menu.value = m;

        // Build category list: prepend "All Items"
        if (selectedCatId.isEmpty) {
          selectedCatId.value = '__all__';
        }
      } else {
        errorMsg.value = 'Menu not found for this restaurant.';
      }
      isLoadingMenu.value = false;
    }, onError: (e) {
      errorMsg.value = 'Failed to load menu: $e';
      isLoadingMenu.value = false;
    });
  }

  // ── Category selection ─────────────────────────────────────────────────────
  void selectCategory(String catId) => selectedCatId.value = catId;

  // ── Qty controls ───────────────────────────────────────────────────────────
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
    if (note.isEmpty) {
      notes.remove(itemId);
    } else {
      notes[itemId] = note;
    }
  }

  // ── Confirm / Add to Order ─────────────────────────────────────────────────
  Future<void> confirmOrder() async {
    if (!hasSelection) return;
    isConfirming.value = true;

    try {
      // Build OrderItemModel list from cart
      final newItems = cartRows.map((r) {
        return OrderItemModel(
          itemId:       r.itemId,
          itemName:     r.name,
          categoryName: _categoryName(r.category),
          quantity:     r.qty,
          unitPrice:    r.price,
          totalPrice:   r.price * r.qty,
          specialNote:  r.note,
          status:       'pending',
        );
      }).toList();

      if (existingOrder != null) {
        // Merge new items with existing items (update quantities if same itemId)
        final merged = _mergeItems(existingOrder!.items, newItems);
        await _orderService.updateOrderItems(
          orderId:    existingOrder!.orderId,
          items:      merged,
          restaurant: restaurant,
        );
      } else {
        // Create a brand-new order
        await _orderService.createOrder(
          restaurant: restaurant,
          table:      table,
          items:      newItems,
        );
      }

      Get.back();
      Get.snackbar(
        'Added!',
        '$totalItemCount item${totalItemCount != 1 ? 's' : ''} added to order',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isConfirming.value = false;
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _categoryName(String catId) {
    try {
      return categories.firstWhere((c) => c.categoryId == catId).categoryName;
    } catch (_) {
      return '';
    }
  }

  /// Merge newly selected items into existing order items.
  /// If the same itemId already exists, add quantities.
  List<OrderItemModel> _mergeItems(
    List<OrderItemModel> existing,
    List<OrderItemModel> newItems,
  ) {
    final map = <String, OrderItemModel>{
      for (final i in existing) i.itemId: i,
    };
    for (final n in newItems) {
      if (map.containsKey(n.itemId)) {
        final old = map[n.itemId]!;
        final mergedQty = old.quantity + n.quantity;
        map[n.itemId] = OrderItemModel(
          itemId:       old.itemId,
          itemName:     old.itemName,
          categoryName: old.categoryName,
          quantity:     mergedQty,
          unitPrice:    old.unitPrice,
          totalPrice:   old.unitPrice * mergedQty,
          specialNote:  n.specialNote.isNotEmpty ? n.specialNote : old.specialNote,
          status:       old.status,
        );
      } else {
        map[n.itemId] = n;
      }
    }
    return map.values.toList();
  }

  String fmt(double v) => '\$${v.toStringAsFixed(2)}';
}

/// Lightweight DTO for the bottom summary bar
class _CartRow {
  final String itemId;
  final String name;
  final int    qty;
  final double price;
  final String note;
  final String category;
  const _CartRow({
    required this.itemId,
    required this.name,
    required this.qty,
    required this.price,
    required this.note,
    required this.category,
  });
}