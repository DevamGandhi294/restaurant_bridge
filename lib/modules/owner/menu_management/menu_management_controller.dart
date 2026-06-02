import 'dart:io';
import 'package:cafebridge/data/models/menu_model.dart';
import 'package:cafebridge/data/services/firebase_service.dart';
import 'package:cafebridge/data/services/menu_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class MenuManagementController extends GetxController {
  final MenuService _menuService = Get.find<MenuService>();
  final FirebaseService _firebase = Get.find<FirebaseService>();
  final _uuid = const Uuid();

  // ── Core state ─────────────────────────────────────────────────────────────
  final Rx<MenuModel?> menu = Rx<MenuModel?>(null);
  final RxString selectedCategoryId = 'all'.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  // ── Form state (Add / Edit bottom sheet) ───────────────────────────────────
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final RxString formCategoryId = ''.obs;
  final RxBool formAvailable = true.obs;
  final Rx<File?> pickedImage = Rx<File?>(null);
  final RxString existingImageUrl = ''.obs;

  // null → add mode; non-null → edit mode
  MenuItemModel? _editingItem;

  // ── Convenience getters ────────────────────────────────────────────────────
  String? get restaurantId => _firebase.currentRestaurantId;

  List<MenuCategoryModel> get categories => menu.value?.categories ?? [];

  List<MenuItemModel> get filteredItems {
    final m = menu.value;
    if (m == null) return [];
    if (selectedCategoryId.value == 'all') return m.items;
    return m.itemsByCategory(selectedCategoryId.value);
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    loadMenu();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    priceCtrl.dispose();
    descCtrl.dispose();
    super.onClose();
  }

  // ── Load ───────────────────────────────────────────────────────────────────
  Future<void> loadMenu() async {
    isLoading.value = true;
    try {
      final fetchedMenu = await _menuService.getMenu(restaurantId!);
      menu.value = fetchedMenu ?? MenuModel(restaurantId: restaurantId!, categories: [], items: []);
    } catch (e) {
      _err('Failed to load menu', e);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Category operations ────────────────────────────────────────────────────
  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || menu.value == null) return;
    try {
      await _menuService.addCategory(
        restaurantId: restaurantId!,
        currentMenu: menu.value!,
        categoryName: trimmed,
      );
      await loadMenu();
    } catch (e) {
      _err('Failed to add category', e);
    }
  }

  Future<void> deleteCategory(MenuCategoryModel category) async {
    final confirm = await _confirmDialog(
      title: 'Delete Category',
      message:
          'Delete "${category.categoryName}"? All items in this category will also be removed.',
    );
    if (!confirm || menu.value == null) return;
    try {
      await _menuService.deleteCategory(
        restaurantId: restaurantId!,
        currentMenu: menu.value!,
        categoryId: category.categoryId,
      );
      if (selectedCategoryId.value == category.categoryId) {
        selectedCategoryId.value = 'all';
      }
      await loadMenu();
    } catch (e) {
      _err('Failed to delete category', e);
    }
  }

  void showAddCategoryDialog() {
    final ctrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Desserts'),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB85C2A),
            ),
            onPressed: () {
              Get.back();
              addCategory(ctrl.text);
            },
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── Item operations ────────────────────────────────────────────────────────
  Future<void> saveItem() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (menu.value == null) return;
    isSaving.value = true;

    try {
      // Upload image if a new one was picked
      String imageUrl = existingImageUrl.value;
      if (pickedImage.value != null) {
        imageUrl = await _firebase.uploadMenuItemImage(
          restaurantId: restaurantId!,
          imageFile: pickedImage.value!,
        );
      }

      final double price = double.tryParse(priceCtrl.text.trim()) ?? 0;

      if (_editingItem == null) {
        // ── ADD ──
        final newItem = MenuItemModel(
          itemId: _uuid.v4(),
          categoryId: formCategoryId.value,
          itemName: nameCtrl.text.trim(),
          description: descCtrl.text.trim(),
          price: price,
          imageUrl: imageUrl,
          isAvailable: formAvailable.value,
        );
        await _menuService.addItem(
          restaurantId: restaurantId!,
          currentMenu: menu.value!,
          item: newItem,
        );
      } else {
        // ── UPDATE ──
        final updated = MenuItemModel(
          itemId: _editingItem!.itemId,
          categoryId: formCategoryId.value,
          itemName: nameCtrl.text.trim(),
          description: descCtrl.text.trim(),
          price: price,
          imageUrl: imageUrl,
          isAvailable: formAvailable.value,
        );
        await _menuService.updateItem(
          restaurantId: restaurantId!,
          currentMenu: menu.value!,
          updatedItem: updated,
        );
      }

      await loadMenu();
      Get.back(); // close bottom sheet
    } catch (e) {
      _err('Failed to save item', e);
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteItem(MenuItemModel item) async {
    final confirm = await _confirmDialog(
      title: 'Delete Item',
      message: 'Delete "${item.itemName}"?',
    );
    if (!confirm || menu.value == null) return;
    try {
      await _menuService.deleteItem(
        restaurantId: restaurantId!,
        currentMenu: menu.value!,
        itemId: item.itemId,
      );
      await loadMenu();
    } catch (e) {
      _err('Failed to delete item', e);
    }
  }

  Future<void> toggleAvailability(MenuItemModel item) async {
    if (menu.value == null) return;
    try {
      await _menuService.toggleItemAvailability(
        restaurantId: restaurantId!,
        currentMenu: menu.value!,
        itemId: item.itemId,
      );
      await loadMenu();
    } catch (e) {
      _err('Failed to update availability', e);
    }
  }

  // ── Bottom sheet openers ───────────────────────────────────────────────────
  void openAddItemSheet() {
    _editingItem = null;
    nameCtrl.clear();
    priceCtrl.clear();
    descCtrl.clear();
    formCategoryId.value = categories.isNotEmpty ? categories.first.categoryId : '';
    formAvailable.value = true;
    pickedImage.value = null;
    existingImageUrl.value = '';
    _showSheet();
  }

  void openEditItemSheet(MenuItemModel item) {
    _editingItem = item;
    nameCtrl.text = item.itemName;
    priceCtrl.text = item.price.toStringAsFixed(2);
    descCtrl.text = item.description;
    formCategoryId.value = item.categoryId;
    formAvailable.value = item.isAvailable;
    pickedImage.value = null;
    existingImageUrl.value = item.imageUrl;
    _showSheet();
  }

  void _showSheet() {
    Get.bottomSheet(
      const MenuItemBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
    );
  }

  Future<void> pickImage() async {
    final xFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (xFile != null) pickedImage.value = File(xFile.path);
  }

  void selectCategory(String id) => selectedCategoryId.value = id;

  // ── Helpers ────────────────────────────────────────────────────────────────
  Future<bool> _confirmDialog({
    required String title,
    required String message,
  }) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Get.back(result: true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _err(String msg, Object e) {
    debugPrint('$msg: $e');
    Get.snackbar(
      'Error',
      msg,
      backgroundColor: Colors.red.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add / Edit bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class MenuItemBottomSheet extends GetView<MenuManagementController> {
  const MenuItemBottomSheet({super.key});

  static const Color _brown = Color(0xFFB85C2A);

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final isEdit = c._editingItem != null;
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomPad),
      child: SingleChildScrollView(
        child: Form(
          key: c.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                isEdit ? 'Edit Item' : 'Add New Item',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Image picker
              Obx(() {
                final img = c.pickedImage.value;
                final url = c.existingImageUrl.value;
                return GestureDetector(
                  onTap: c.pickImage,
                  child: Container(
                    height: 130,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F0ED),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                      image: img != null
                          ? DecorationImage(
                              image: FileImage(img),
                              fit: BoxFit.cover,
                            )
                          : (url.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(url),
                                  fit: BoxFit.cover,
                                )
                              : null),
                    ),
                    child: img == null && url.isEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  size: 36, color: Colors.grey.shade400),
                              const SizedBox(height: 6),
                              Text(
                                'Upload photo (optional)',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          )
                        : Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: Colors.black54,
                                child: const Icon(Icons.edit,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                  ),
                );
              }),
              const SizedBox(height: 14),

              // Item name
              _field(
                controller: c.nameCtrl,
                label: 'Item Name',
                capitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              // Category dropdown
              Obx(() => DropdownButtonFormField<String>(
                    value: c.formCategoryId.value.isNotEmpty
                        ? c.formCategoryId.value
                        : null,
                    decoration: _dec('Category'),
                    items: c.categories
                        .map((cat) => DropdownMenuItem(
                              value: cat.categoryId,
                              child: Text(cat.categoryName),
                            ))
                        .toList(),
                    onChanged: (v) => c.formCategoryId.value = v ?? '',
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  )),
              const SizedBox(height: 12),

              // Price
              _field(
                controller: c.priceCtrl,
                label: 'Price (\$)',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Description
              _field(
                controller: c.descCtrl,
                label: 'Description',
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Available toggle
              Obx(() => Row(
                    children: [
                      const Text('Available',
                          style: TextStyle(fontSize: 15)),
                      const Spacer(),
                      Switch(
                        value: c.formAvailable.value,
                        onChanged: (v) => c.formAvailable.value = v,
                        activeColor: _brown,
                      ),
                    ],
                  )),
              const SizedBox(height: 20),

              // Save button
              Obx(() => SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: c.isSaving.value ? null : c.saveItem,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brown,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: c.isSaving.value
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              isEdit ? 'Update Item' : 'Add Item',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      maxLines: maxLines,
      decoration: _dec(label),
      validator: validator,
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFB85C2A)),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}