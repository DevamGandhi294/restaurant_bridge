class OrderItemModel {
  final String itemId;
  final String itemName;
  final String categoryName;
  int quantity;
  final double unitPrice;
  double totalPrice;
  final String specialNote;
  String status;

  OrderItemModel({
    required this.itemId,
    required this.itemName,
    required this.categoryName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.specialNote = '',
    this.status = 'pending',
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      itemId: map['item_id'] ?? '',
      itemName: map['item_name'] ?? '',
      categoryName: map['category_name'] ?? '',
      quantity: map['quantity'] ?? 1,
      unitPrice: (map['unit_price'] ?? 0).toDouble(),
      totalPrice: (map['total_price'] ?? 0).toDouble(),
      specialNote: map['special_note'] ?? '',
      status: map['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'item_id': itemId,
      'item_name': itemName,
      'category_name': categoryName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'special_note': specialNote,
      'status': status,
    };
  }
}