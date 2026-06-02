import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────

enum OrderStatus { newOrder, preparing, ready }

enum ChefViewMode { tableView, itemView }

// ─────────────────────────────────────────────────────────────────────────────
// OrderItem
// ─────────────────────────────────────────────────────────────────────────────

class OrderItem {
  final String name;
  final int qty;
  final String? notes;    // allergy / special requests  → shown in red
  final String? variant;  // e.g. "Medium Rare", "Large" → shown in italic
  bool isDone;            // per-item checkbox in Table View

  OrderItem({
    required this.name,
    required this.qty,
    this.notes,
    this.variant,
    this.isDone = false,
  });

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
        name: m['name'] as String? ?? '',
        qty: (m['qty'] as num?)?.toInt() ?? 1,
        notes: m['notes'] as String?,
        variant: m['variant'] as String?,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// ActiveOrder
// ─────────────────────────────────────────────────────────────────────────────

class ActiveOrder {
  final String id;
  final List<int> tableNumbers;   // [3] or [3,5] for merged tables
  final int orderNumber;          // e.g. 421
  final int pax;                  // number of guests
  final List<OrderItem> items;
  final bool isUrgent;
  final OrderStatus status;
  final DateTime createdAt;

  ActiveOrder({
    required this.id,
    required this.tableNumbers,
    required this.orderNumber,
    required this.pax,
    required this.items,
    required this.isUrgent,
    required this.status,
    required this.createdAt,
  });

  /// "T-08" or "T-03+T-05"
  String get tableLabel =>
      tableNumbers.map((n) => 'T-${n.toString().padLeft(2, '0')}').join('+');

  ActiveOrder copyWith({OrderStatus? status}) => ActiveOrder(
        id: id,
        tableNumbers: tableNumbers,
        orderNumber: orderNumber,
        pax: pax,
        items: items,
        isUrgent: isUrgent,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  factory ActiveOrder.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ActiveOrder(
      id: doc.id,
      tableNumbers: List<int>.from(
          d['tableNumbers'] ?? [d['tableNumber'] ?? 0]),
      orderNumber: (d['orderNumber'] as num?)?.toInt() ?? 0,
      pax: (d['pax'] as num?)?.toInt() ?? 1,
      items: (d['items'] as List<dynamic>? ?? [])
          .map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      isUrgent: d['isUrgent'] as bool? ?? false,
      status: _parseStatus(d['status'] as String? ?? 'new'),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static OrderStatus _parseStatus(String s) {
    switch (s) {
      case 'preparing':
        return OrderStatus.preparing;
      case 'ready':
        return OrderStatus.ready;
      default:
        return OrderStatus.newOrder;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WaiterMessage
// ─────────────────────────────────────────────────────────────────────────────

class WaiterMessage {
  final String id;
  final int tableNumber;
  final String text;
  final bool isUrgent;
  final bool isRead;
  final DateTime sentAt;

  const WaiterMessage({
    required this.id,
    required this.tableNumber,
    required this.text,
    required this.isUrgent,
    required this.isRead,
    required this.sentAt,
  });

  factory WaiterMessage.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return WaiterMessage(
      id: doc.id,
      tableNumber: (d['tableNumber'] as num).toInt(),
      text: d['text'] as String,
      isUrgent: d['isUrgent'] as bool? ?? false,
      isRead: d['isRead'] as bool? ?? false,
      sentAt: (d['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AggregatedItem  –  used in Item View
// ─────────────────────────────────────────────────────────────────────────────

class AggregatedItem {
  final String name;
  int totalQty;
  final List<String> tableLabels;
  bool isDone;

  // How many minutes this item typically takes to prepare.
  // Pulled from the menu_items collection if available, else defaults to 10.
  final int avgPrepMinutes;

  AggregatedItem({
    required this.name,
    required this.totalQty,
    required this.tableLabels,
    this.isDone = false,
    this.avgPrepMinutes = 10,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// ChefController
// ─────────────────────────────────────────────────────────────────────────────

class ChefController extends GetxController {
  // ── Firebase ──────────────────────────────────────────────────────────────
  final _db = FirebaseFirestore.instance;

  // ── Reactive state ────────────────────────────────────────────────────────
  final orders   = <ActiveOrder>[].obs;
  final messages = <WaiterMessage>[].obs;
  final viewMode = ChefViewMode.tableView.obs;
  final isBlinking = false.obs;

  /// orderId → elapsed Duration, updated every second
  final elapsedTimes = <String, Duration>{}.obs;

  /// Cache of per-item average prep times from Firestore (item name → minutes)
  final _prepTimeCache = <String, int>{};

  // ── Internals ─────────────────────────────────────────────────────────────
  StreamSubscription<QuerySnapshot>? _ordersSub;
  StreamSubscription<QuerySnapshot>? _messagesSub;
  Timer? _ticker;
  Timer? _blinkTimer;
  final _player = AudioPlayer();

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _loadPrepTimeCache();
    _listenToOrders();
    _listenToMessages();
    _startTicker();
    _startBlinkAnimation();
  }

  @override
  void onClose() {
    _ordersSub?.cancel();
    _messagesSub?.cancel();
    _ticker?.cancel();
    _blinkTimer?.cancel();
    _player.dispose();
    super.onClose();
  }

  // ── Computed getters ──────────────────────────────────────────────────────

  int get unreadCount => messages.where((m) => !m.isRead).length;

  /// Average prep time string, e.g. "14m". Based on currently preparing orders.
  String get avgPrepTime {
    final active = orders
        .where((o) => o.status == OrderStatus.preparing)
        .toList();
    if (active.isEmpty) {
      final done = orders.where((o) => o.status == OrderStatus.ready).toList();
      if (done.isEmpty) return '—';
      final total = done.fold<int>(
          0, (s, o) => s + DateTime.now().difference(o.createdAt).inMinutes);
      return '${(total / done.length).round()}m';
    }
    final total = active.fold<int>(
        0, (s, o) => s + DateTime.now().difference(o.createdAt).inMinutes);
    return '${(total / active.length).round()}m';
  }

  /// Number of orders that have been marked ready today.
  int get servedCount =>
      orders.where((o) => o.status == OrderStatus.ready).length;

  /// Aggregated item list for Item View.
  List<AggregatedItem> get aggregatedItems {
    final map = <String, AggregatedItem>{};
    for (final order in orders) {
      for (final item in order.items) {
        if (map.containsKey(item.name)) {
          map[item.name]!.totalQty += item.qty;
          if (!map[item.name]!.tableLabels.contains(order.tableLabel)) {
            map[item.name]!.tableLabels.add(order.tableLabel);
          }
        } else {
          map[item.name] = AggregatedItem(
            name: item.name,
            totalQty: item.qty,
            tableLabels: [order.tableLabel],
            avgPrepMinutes: _prepTimeCache[item.name] ?? 10,
          );
        }
      }
    }
    return map.values.toList();
  }

  // ── Real-time listeners ───────────────────────────────────────────────────

  void _listenToOrders() {
    _ordersSub = _db
        .collection('orders')
        .where('status', whereIn: ['new', 'preparing', 'ready'])
        .orderBy('createdAt', descending: false)
        .snapshots()
        .listen((snap) {
          final previousIds = orders.map((o) => o.id).toSet();
          final incoming = snap.docs.map(ActiveOrder.fromFirestore).toList();
          final incomingIds = incoming.map((o) => o.id).toSet();

          final brandNew = incomingIds.difference(previousIds);
          if (brandNew.isNotEmpty) _playNewOrderSound();

          elapsedTimes.removeWhere((id, _) => !incomingIds.contains(id));
          orders.assignAll(incoming);
        });
  }

  void _listenToMessages() {
    _messagesSub = _db
        .collection('messages')
        .where('recipient', isEqualTo: 'chef')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .listen((snap) {
          messages.assignAll(
              snap.docs.map(WaiterMessage.fromFirestore).toList());
        });
  }

  /// Optionally load avg prep time from a `menu_items` collection.
  Future<void> _loadPrepTimeCache() async {
    try {
      final snap = await _db.collection('menu_items').get();
      for (final doc in snap.docs) {
        final d = doc.data();
        final name = d['name'] as String?;
        final mins = (d['avg_prep_minutes'] as num?)?.toInt();
        if (name != null && mins != null) {
          _prepTimeCache[name] = mins;
        }
      }
    } catch (_) {
      // Non-critical – falls back to default 10m per item.
    }
  }

  // ── Ticker ────────────────────────────────────────────────────────────────

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      for (final order in orders) {
        elapsedTimes[order.id] = now.difference(order.createdAt);
      }
    });
  }

  void _startBlinkAnimation() {
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      isBlinking.toggle();
    });
  }

  Future<void> _playNewOrderSound() async {
    try {
      await _player.play(AssetSource('sounds/new_order.mp3'));
    } catch (_) {}
  }

  // ── Order status actions ──────────────────────────────────────────────────

  /// NEW → PREPARING (tapping "Preparing" button)
  Future<void> advanceOrderStatus(ActiveOrder order) async {
    final next = _nextStatus(order.status);
    if (next == null) return;
    await _writeStatus(order.id, next);
  }

  /// Shortcut: NEW → READY directly (tapping outlined "Ready" button)
  Future<void> markOrderReady(ActiveOrder order) async {
    await _writeStatus(order.id, OrderStatus.ready);
  }

  Future<void> _writeStatus(String orderId, OrderStatus status) async {
    await _db.collection('orders').doc(orderId).update({
      'status': _statusToString(status),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // Optimistic local update so UI responds instantly.
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      orders[idx] = orders[idx].copyWith(status: status);
      orders.refresh();
    }
  }

  OrderStatus? _nextStatus(OrderStatus s) {
    switch (s) {
      case OrderStatus.newOrder:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.ready;
      case OrderStatus.ready:
        return null;
    }
  }

  String _statusToString(OrderStatus s) {
    switch (s) {
      case OrderStatus.newOrder:
        return 'new';
      case OrderStatus.preparing:
        return 'preparing';
      case OrderStatus.ready:
        return 'ready';
    }
  }

  // ── Per-item checkbox (Table View) ────────────────────────────────────────

  /// Toggles the [isDone] flag on a single item row inside an order card.
  void toggleItemCheck(ActiveOrder order, OrderItem item) {
    item.isDone = !item.isDone;
    orders.refresh(); // triggers Obx rebuild
  }

  // ── Aggregated item done toggle (Item View) ───────────────────────────────

  void toggleItemDone(AggregatedItem item) {
    item.isDone = !item.isDone;
    orders.refresh();
  }

  // ── Messages ──────────────────────────────────────────────────────────────

  Future<void> markMessageAsRead(String messageId) async {
    await _db
        .collection('messages')
        .doc(messageId)
        .update({'isRead': true});
  }

  // ── View toggle ───────────────────────────────────────────────────────────

  void setViewMode(ChefViewMode mode) => viewMode.value = mode;

  // ── Helpers ───────────────────────────────────────────────────────────────

  String formatElapsed(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}