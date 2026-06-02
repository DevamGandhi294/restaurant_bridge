import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';
import '../models/table_model.dart';
import '../models/restaurant_model.dart';
import 'firebase_service.dart';
import '../../core/constants/app_constants.dart';

class OrderService extends GetxService {
  final FirebaseService _firebase = Get.find();

  double _calculateSubtotal(List<OrderItemModel> items) {
    return items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  double _calculateGst(double subtotal, double gstPercentage) {
    return (subtotal * gstPercentage) / 100;
  }

  Future<String> createOrder({
    required RestaurantModel restaurant,
    required TableModel table,
    required List<OrderItemModel> items,
    bool isUrgent = false,
    bool isMerged = false,
    List<int> mergedFromTables = const [],
  }) async {
    final subtotal = _calculateSubtotal(items);
    final gstAmount = restaurant.invoiceWithGst
        ? _calculateGst(subtotal, restaurant.gstPercentage)
        : 0.0;
    final now = DateTime.now();

    final order = OrderModel(
      orderId: '',
      restaurantId: restaurant.restaurantId,
      tableId: table.tableId,
      tableNumber: table.tableNumber,
      status: AppConstants.pending,
      isUrgent: isUrgent,
      items: items,
      subtotal: subtotal,
      gstAmount: gstAmount,
      totalAmount: subtotal + gstAmount,
      isMerged: isMerged,
      mergedFromTables: mergedFromTables,
      createdAt: now,
      updatedAt: now,
    );

    final orderId = await _firebase.createOrder(order);

    await _firebase.updateTable(table.tableId, {
      'status': AppConstants.occupied,
      'current_order_id': orderId,
      'occupied_since': FieldValue.serverTimestamp(),
    });

    return orderId;
  }

  Future<void> updateOrderItems({
    required String orderId,
    required List<OrderItemModel> items,
    required RestaurantModel restaurant,
  }) async {
    final subtotal = _calculateSubtotal(items);
    final gstAmount = restaurant.invoiceWithGst
        ? _calculateGst(subtotal, restaurant.gstPercentage)
        : 0.0;

    await _firebase.updateOrder(orderId, {
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'gst_amount': gstAmount,
      'total_amount': subtotal + gstAmount,
    });
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firebase.updateOrder(orderId, {'status': status});
  }

  Future<void> serveOrder({
    required OrderModel order,
    required String restaurantId,
  }) async {
    await _firebase.updateOrder(order.orderId, {
      'status': AppConstants.served,
      'served_at': FieldValue.serverTimestamp(),
    });

    await _firebase.updateTable(order.tableId, {
      'status': AppConstants.free,
      'current_order_id': null,
      'occupied_since': null,
      'is_merged': false,
      'merged_with_tables': [],
    });

    await _firebase.logRevenue(restaurantId, order);
  }

  Future<void> cancelOrder({
    required String orderId,
    required String tableId,
  }) async {
    await _firebase.updateOrder(orderId, {
      'status': AppConstants.cancelled,
    });

    await _firebase.updateTable(tableId, {
      'status': AppConstants.free,
      'current_order_id': null,
      'occupied_since': null,
    });
  }

  Future<void> mergeTables({
    required OrderModel primaryOrder,
    required TableModel secondaryTable,
    required RestaurantModel restaurant,
  }) async {
    final mergedTables = [
      ...primaryOrder.mergedFromTables,
      secondaryTable.tableNumber
    ];

    await _firebase.updateOrder(primaryOrder.orderId, {
      'is_merged': true,
      'merged_from_tables': mergedTables,
    });

    await _firebase.updateTable(secondaryTable.tableId, {
      'status': AppConstants.occupied,
      'current_order_id': primaryOrder.orderId,
      'is_merged': true,
      'merged_with_tables': [primaryOrder.tableNumber],
    });
  }
}