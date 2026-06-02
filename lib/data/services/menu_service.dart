import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../models/menu_model.dart';
import 'firebase_service.dart';

class MenuService extends GetxService {
  final FirebaseService _firebase = Get.find();
  final _uuid = const Uuid();

  Future<MenuModel?> getMenu(String restaurantId) async {
    return await _firebase.getMenu(restaurantId);
  }

  Future<void> addCategory({
    required String restaurantId,
    required MenuModel currentMenu,
    required String categoryName,
  }) async {
    final newCategory = MenuCategoryModel(
      categoryId: _uuid.v4(),
      categoryName: categoryName,
      sortOrder: currentMenu.categories.length,
    );
    final updated = [...currentMenu.categories, newCategory];
    await _firebase.updateMenu(restaurantId, {
      'categories': updated.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> deleteCategory({
    required String restaurantId,
    required MenuModel currentMenu,
    required String categoryId,
  }) async {
    final updatedCategories =
        currentMenu.categories.where((e) => e.categoryId != categoryId).toList();
    final updatedItems =
        currentMenu.items.where((e) => e.categoryId != categoryId).toList();
    await _firebase.updateMenu(restaurantId, {
      'categories': updatedCategories.map((e) => e.toMap()).toList(),
      'items': updatedItems.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> addItem({
    required String restaurantId,
    required MenuModel currentMenu,
    required MenuItemModel item,
  }) async {
    final newItem = MenuItemModel(
      itemId: _uuid.v4(),
      categoryId: item.categoryId,
      itemName: item.itemName,
      description: item.description,
      price: item.price,
      imageUrl: item.imageUrl,
      isAvailable: true,
    );
    final updated = [...currentMenu.items, newItem];
    await _firebase.updateMenu(restaurantId, {
      'items': updated.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> updateItem({
    required String restaurantId,
    required MenuModel currentMenu,
    required MenuItemModel updatedItem,
  }) async {
    final updated = currentMenu.items
        .map((e) => e.itemId == updatedItem.itemId ? updatedItem : e)
        .toList();
    await _firebase.updateMenu(restaurantId, {
      'items': updated.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> deleteItem({
    required String restaurantId,
    required MenuModel currentMenu,
    required String itemId,
  }) async {
    final updated =
        currentMenu.items.where((e) => e.itemId != itemId).toList();
    await _firebase.updateMenu(restaurantId, {
      'items': updated.map((e) => e.toMap()).toList(),
    });
  }

  Future<void> toggleItemAvailability({
    required String restaurantId,
    required MenuModel currentMenu,
    required String itemId,
  }) async {
    final updated = currentMenu.items.map((e) {
      if (e.itemId == itemId) {
        e.isAvailable = !e.isAvailable;
      }
      return e;
    }).toList();
    await _firebase.updateMenu(restaurantId, {
      'items': updated.map((e) => e.toMap()).toList(),
    });
  }
}