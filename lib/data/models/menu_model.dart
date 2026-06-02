class MenuCategoryModel {
  final String categoryId;
  final String categoryName;
  final int sortOrder;

  MenuCategoryModel({
    required this.categoryId,
    required this.categoryName,
    required this.sortOrder,
  });

  factory MenuCategoryModel.fromMap(Map<String, dynamic> map) {
    return MenuCategoryModel(
      categoryId: map['category_id'] ?? '',
      categoryName: map['category_name'] ?? '',
      sortOrder: map['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'sort_order': sortOrder,
    };
  }
}

class MenuItemModel {
  final String itemId;
  final String categoryId;
  final String itemName;
  final String description;
  final double price;
  final String imageUrl;
  bool isAvailable;

  MenuItemModel({
    required this.itemId,
    required this.categoryId,
    required this.itemName,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
  });

  factory MenuItemModel.fromMap(Map<String, dynamic> map) {
    return MenuItemModel(
      itemId: map['item_id'] ?? '',
      categoryId: map['category_id'] ?? '',
      itemName: map['item_name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['image_url'] ?? '',
      isAvailable: map['is_available'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'item_id': itemId,
      'category_id': categoryId,
      'item_name': itemName,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
    };
  }
}

class MenuModel {
  final String restaurantId;
  final List<MenuCategoryModel> categories;
  final List<MenuItemModel> items;

  MenuModel({
    required this.restaurantId,
    required this.categories,
    required this.items,
  });

  factory MenuModel.fromMap(Map<String, dynamic> map, String id) {
    return MenuModel(
      restaurantId: id,
      categories: (map['categories'] as List<dynamic>? ?? [])
          .map((e) => MenuCategoryModel.fromMap(e))
          .toList(),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => MenuItemModel.fromMap(e))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categories': categories.map((e) => e.toMap()).toList(),
      'items': items.map((e) => e.toMap()).toList(),
    };
  }

  List<MenuItemModel> itemsByCategory(String categoryId) {
    return items.where((e) => e.categoryId == categoryId).toList();
  }
}