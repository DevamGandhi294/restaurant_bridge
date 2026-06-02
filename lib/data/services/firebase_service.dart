import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/restaurant_model.dart';
import '../models/table_model.dart';
import '../models/menu_model.dart';
import '../models/order_model.dart';
import '../models/message_model.dart';
import '../../core/constants/app_constants.dart';
import '../../constants/storage_keys.dart';

class FirebaseService extends GetxService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _localStorage = GetStorage();

  String? get currentRestaurantId => _localStorage.read<String>(StorageKeys.restaurantId);

  // ─── Restaurant ───────────────────────────────────────────
  Future<String> createRestaurant({required String uid, required RestaurantModel restaurant}) async {
    final docRef = _db.collection(AppConstants.restaurants).doc(uid);
    await docRef.set(restaurant.toMap());
    return uid;
  }

  Future<void> createDefaultTables(String restaurantId, {required int count}) async {
    await createTablesForRestaurant(restaurantId, count);
  }

  Future<RestaurantModel?> getRestaurant(String id) async {
    final doc = await _db
        .collection(AppConstants.restaurants)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return RestaurantModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateRestaurant({required String restaurantId, required Map<String, dynamic> data}) async {
    await _db
        .collection(AppConstants.restaurants)
        .doc(restaurantId)
        .update(data);
  }

  Future<Map<String, dynamic>?> getRestaurantDocument() async {
    final id = currentRestaurantId;
    if (id == null) return null;
    final doc = await _db.collection(AppConstants.restaurants).doc(id).get();
    if (!doc.exists) return null;
    return {...doc.data()!, 'id': doc.id};
  }

  Future<bool> restaurantExists(String restaurantId) async {
    final doc = await _db.collection(AppConstants.restaurants).doc(restaurantId).get();
    return doc.exists;
  }

  // ─── Firebase Auth ────────────────────────────────────────
  Future<String?> registerWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user?.uid;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<String?> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user?.uid;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  Future<String?> getEmailByPhone(String phone) async {
    // For this demo, we'll just return null, but in a real app you'd query Firestore
    return null;
  }

  // ─── Firebase Storage ─────────────────────────────────────
  Future<String?> uploadRestaurantLogo(File file) async {
    try {
      final ref = _storage.ref().child('restaurants/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (_) {
      return null;
    }
  }

  Future<String> uploadMenuItemImage({
    required String restaurantId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage.ref().child('menu_items/$restaurantId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (_) {
      return '';
    }
  }

  // ─── Tables ───────────────────────────────────────────────
  Stream<List<TableModel>> tablesStream(String restaurantId) {
    return _db
        .collection(AppConstants.tables)
        .doc(restaurantId)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return [];
      final data = snap.data()!;
      if (data['tables'] == null) return [];
      
      final tablesList = data['tables'] as List<dynamic>;
      return tablesList.map((t) {
        final map = Map<String, dynamic>.from(t as Map);
        map['restaurant_id'] = restaurantId;
        final tableId = '${restaurantId}_t${map['table_number']}';
        return TableModel.fromMap(map, tableId);
      }).toList();
    });
  }

  Future<void> updateTable(String tableId, Map<String, dynamic> data) async {
    final parts = tableId.split('_t');
    if (parts.length < 2) return;
    final restaurantId = parts.sublist(0, parts.length - 1).join('_t');
    final tableNumber = int.tryParse(parts.last);
    if (tableNumber == null) return;

    final docRef = _db.collection(AppConstants.tables).doc(restaurantId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists) return;
      
      final docData = snap.data();
      if (docData == null || docData['tables'] == null) return;
      
      final tablesList = List<dynamic>.from(docData['tables']);
      
      final index = tablesList.indexWhere((t) => t['table_number'] == tableNumber);
      if (index == -1) return;
      
      final updatedTable = Map<String, dynamic>.from(tablesList[index] as Map);
      data.forEach((key, value) {
        updatedTable[key] = value;
      });
      
      tablesList[index] = updatedTable;
      
      tx.update(docRef, {'tables': tablesList});
    });
  }

  Future<void> createTablesForRestaurant(String restaurantId, int totalTables) async {
    final List<Map<String, dynamic>> tablesList = [];
    for (int i = 1; i <= totalTables; i++) {
      tablesList.add({
        'table_number': i,
        'status': AppConstants.free,
        'current_order_id': null,
        'occupied_since': null,
        'is_merged': false,
        'merged_with_tables': [],
      });
    }
    await _db.collection(AppConstants.tables).doc(restaurantId).set({
      'tables': tablesList,
    });
  }

  Future<void> addTableToRestaurant(String restaurantId) async {
    final docRef = _db.collection(AppConstants.tables).doc(restaurantId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists) {
        // If no document exists, create it with table 1
        tx.set(docRef, {
          'tables': [
            {
              'table_number': 1,
              'status': AppConstants.free,
              'current_order_id': null,
              'occupied_since': null,
              'is_merged': false,
              'merged_with_tables': [],
            }
          ]
        });
        return;
      }
      
      final docData = snap.data();
      final tablesList = (docData?['tables'] != null) ? List<dynamic>.from(docData!['tables']) : [];
      
      // Find the highest table number
      int maxTableNumber = 0;
      for (var t in tablesList) {
        final num = t['table_number'] as int? ?? 0;
        if (num > maxTableNumber) maxTableNumber = num;
      }
      
      tablesList.add({
        'table_number': maxTableNumber + 1,
        'status': AppConstants.free,
        'current_order_id': null,
        'occupied_since': null,
        'is_merged': false,
        'merged_with_tables': [],
      });
      
      tx.update(docRef, {'tables': tablesList});
    });
  }

  Future<void> removeTableFromRestaurant(String restaurantId, int tableNumber) async {
    final docRef = _db.collection(AppConstants.tables).doc(restaurantId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists) return;
      
      final docData = snap.data();
      if (docData == null || docData['tables'] == null) return;
      
      final tablesList = List<dynamic>.from(docData['tables']);
      
      final index = tablesList.indexWhere((t) => t['table_number'] == tableNumber);
      if (index == -1) return;
      
      // Do not remove if occupied
      if (tablesList[index]['status'] != AppConstants.free) {
        throw Exception('Cannot delete an occupied table.');
      }
      
      tablesList.removeAt(index);
      
      tx.update(docRef, {'tables': tablesList});
    });
  }

  // ─── Menu ─────────────────────────────────────────────────
  Future<MenuModel?> getMenu(String restaurantId) async {
    final doc = await _db
        .collection(AppConstants.menu)
        .doc(restaurantId)
        .get();
    if (!doc.exists) return null;
    return MenuModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateMenu(String restaurantId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.menu)
        .doc(restaurantId)
        .set(data, SetOptions(merge: true));
  }

  // ─── Orders ───────────────────────────────────────────────
  Stream<List<OrderModel>> activeOrdersStream(String restaurantId) {
    return _db
        .collection(AppConstants.orders)
        .where('restaurant_id', isEqualTo: restaurantId)
        .where('status', whereNotIn: [
          AppConstants.served,
          AppConstants.cancelled
        ])
        .orderBy('created_at', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => OrderModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<String> createOrder(OrderModel order) async {
    final ref = _db.collection(AppConstants.orders).doc();
    await ref.set(order.toMap());
    return ref.id;
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    await _db
        .collection(AppConstants.orders)
        .doc(orderId)
        .update({...data, 'updated_at': FieldValue.serverTimestamp()});
  }

  // ─── Messages ─────────────────────────────────────────────
  Stream<List<MessageModel>> messagesStream(String restaurantId) {
    return _db
        .collection(AppConstants.messages)
        .where('restaurant_id', isEqualTo: restaurantId)
        .where('is_read', isEqualTo: false)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => MessageModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> sendMessage(MessageModel message) async {
    await _db
        .collection(AppConstants.messages)
        .add(message.toMap());
  }

  Future<void> markMessageRead(String messageId) async {
    await _db
        .collection(AppConstants.messages)
        .doc(messageId)
        .update({'is_read': true});
  }

  // ─── Daily Revenue ────────────────────────────────────────
  Future<void> logRevenue(String restaurantId, OrderModel order) async {
    final today = DateTime.now();
    final dateKey =
        '${restaurantId}_${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final ref = _db
        .collection(AppConstants.dailyRevenue)
        .doc(dateKey);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        tx.set(ref, {
          'restaurant_id': restaurantId,
          'date': dateKey.split('_').last,
          'total_orders': 1,
          'total_revenue': order.totalAmount,
          'gst_collected': order.gstAmount,
          'orders': [
            {
              'order_id': order.orderId,
              'table_number': order.tableNumber,
              'total_amount': order.totalAmount,
              'served_at': FieldValue.serverTimestamp(),
            }
          ],
        });
      } else {
        tx.update(ref, {
          'total_orders': FieldValue.increment(1),
          'total_revenue': FieldValue.increment(order.totalAmount),
          'gst_collected': FieldValue.increment(order.gstAmount),
          'orders': FieldValue.arrayUnion([
            {
              'order_id': order.orderId,
              'table_number': order.tableNumber,
              'total_amount': order.totalAmount,
              'served_at': FieldValue.serverTimestamp(),
            }
          ]),
        });
      }
    });
  }
}