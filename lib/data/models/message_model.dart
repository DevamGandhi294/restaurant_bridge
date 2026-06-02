import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String messageId;
  final String restaurantId;
  final String from;
  final int? tableNumber;
  final String text;
  final String? tag;
  bool isRead;
  final DateTime createdAt;

  MessageModel({
    required this.messageId,
    required this.restaurantId,
    required this.from,
    this.tableNumber,
    required this.text,
    this.tag,
    required this.isRead,
    required this.createdAt,
  });

  bool get isUrgent => tag == 'urgent';
  bool get fromWaiter => from == 'waiter';
  bool get fromChef => from == 'chef';

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    return MessageModel(
      messageId: id,
      restaurantId: map['restaurant_id'] ?? '',
      from: map['from'] ?? '',
      tableNumber: map['table_number'],
      text: map['text'] ?? '',
      tag: map['tag'],
      isRead: map['is_read'] ?? false,
      createdAt: (map['created_at'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'restaurant_id': restaurantId,
      'from': from,
      'table_number': tableNumber,
      'text': text,
      'tag': tag,
      'is_read': isRead,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}