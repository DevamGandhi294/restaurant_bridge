import 'package:cloud_firestore/cloud_firestore.dart';

class TableModel {
  final String tableId;
  final String restaurantId;
  final int tableNumber;
  final String status;
  final String? currentOrderId;
  final DateTime? occupiedSince;
  final bool isMerged;
  final List<int> mergedWithTables;
  final String? floor;

  TableModel({
    required this.tableId,
    required this.restaurantId,
    required this.tableNumber,
    required this.status,
    this.currentOrderId,
    this.occupiedSince,
    this.isMerged = false,
    this.mergedWithTables = const [],
    this.floor,
  });

  bool get isFree => status == 'free';
  bool get isOccupied => status == 'occupied';

  factory TableModel.fromMap(Map<String, dynamic> map, String id) {
    return TableModel(
      tableId: id,
      restaurantId: map['restaurant_id'] ?? '',
      tableNumber: map['table_number'] ?? 0,
      status: map['status'] ?? 'free',
      currentOrderId: map['current_order_id'],
      occupiedSince: map['occupied_since'] != null
          ? (map['occupied_since'] as Timestamp).toDate()
          : null,
      isMerged: map['is_merged'] ?? false,
      mergedWithTables: List<int>.from(map['merged_with_tables'] ?? []),
      floor: map['floor'],
    );
  }

  Object get id => tableId;

  Map<String, dynamic> toMap() {
    return {
      'restaurant_id': restaurantId,
      'table_number': tableNumber,
      'status': status,
      'current_order_id': currentOrderId,
      'occupied_since': occupiedSince != null ? Timestamp.fromDate(occupiedSince!) : null,
      'is_merged': isMerged,
      'merged_with_tables': mergedWithTables,
      'floor': floor,
    };
  }

  TableModel copyWith({
    String? status,
    String? currentOrderId,
    DateTime? occupiedSince,
    bool? isMerged,
    List<int>? mergedWithTables,
    String? floor,
  }) {
    return TableModel(
      tableId: tableId,
      restaurantId: restaurantId,
      tableNumber: tableNumber,
      status: status ?? this.status,
      currentOrderId: currentOrderId ?? this.currentOrderId,
      occupiedSince: occupiedSince ?? this.occupiedSince,
      isMerged: isMerged ?? this.isMerged,
      mergedWithTables: mergedWithTables ?? this.mergedWithTables,
      floor: floor ?? this.floor,
    );
  }
}