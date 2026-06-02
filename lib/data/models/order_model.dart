import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_item_model.dart';

class OrderModel {
  final String orderId;
  final String restaurantId;
  final String tableId;
  final int tableNumber;
  String status;
  bool isUrgent;
  final List<OrderItemModel> items;
  double subtotal;
  double gstAmount;
  double totalAmount;
  final bool isMerged;
  final List<int> mergedFromTables;
  final DateTime createdAt;
  DateTime updatedAt;
  DateTime? servedAt;

  OrderModel({
    required this.orderId,
    required this.restaurantId,
    required this.tableId,
    required this.tableNumber,
    required this.status,
    required this.isUrgent,
    required this.items,
    required this.subtotal,
    required this.gstAmount,
    required this.totalAmount,
    this.isMerged = false,
    this.mergedFromTables = const [],
    required this.createdAt,
    required this.updatedAt,
    this.servedAt,
  });

  bool get isPending => status == 'pending';
  bool get isPreparing => status == 'preparing';
  bool get isReady => status == 'ready';
  bool get isServed => status == 'served';
  bool get isCancelled => status == 'cancelled';

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      orderId: id,
      restaurantId: map['restaurant_id'] ?? '',
      tableId: map['table_id'] ?? '',
      tableNumber: map['table_number'] ?? 0,
      status: map['status'] ?? 'pending',
      isUrgent: map['is_urgent'] ?? false,
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromMap(e))
          .toList(),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      gstAmount: (map['gst_amount'] ?? 0).toDouble(),
      totalAmount: (map['total_amount'] ?? 0).toDouble(),
      isMerged: map['is_merged'] ?? false,
      mergedFromTables: List<int>.from(map['merged_from_tables'] ?? []),
      createdAt: (map['created_at'] as Timestamp).toDate(),
      updatedAt: (map['updated_at'] as Timestamp).toDate(),
      servedAt: map['served_at'] != null
          ? (map['served_at'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'restaurant_id': restaurantId,
      'table_id': tableId,
      'table_number': tableNumber,
      'status': status,
      'is_urgent': isUrgent,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'gst_amount': gstAmount,
      'total_amount': totalAmount,
      'is_merged': isMerged,
      'merged_from_tables': mergedFromTables,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
      'served_at': servedAt != null ? Timestamp.fromDate(servedAt!) : null,
    };
  }

  OrderModel copyWith({
    String? status,
    bool? isUrgent,
    List<OrderItemModel>? items,
    double? subtotal,
    double? gstAmount,
    double? totalAmount,
    DateTime? updatedAt,
    DateTime? servedAt,
  }) {
    return OrderModel(
      orderId: orderId,
      restaurantId: restaurantId,
      tableId: tableId,
      tableNumber: tableNumber,
      status: status ?? this.status,
      isUrgent: isUrgent ?? this.isUrgent,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      gstAmount: gstAmount ?? this.gstAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      isMerged: isMerged,
      mergedFromTables: mergedFromTables,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      servedAt: servedAt ?? this.servedAt,
    );
  }
}