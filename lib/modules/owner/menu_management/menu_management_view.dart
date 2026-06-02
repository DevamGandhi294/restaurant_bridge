import 'package:cafebridge/data/models/menu_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'menu_management_controller.dart';

// ─── Design tokens (match screenshot) ────────────────────────────────────────
const Color _kBrown = Color(0xFFB85C2A);       // primary brand brown-orange
const Color _kBg = Color(0xFFFAF7F5);          // warm off-white background
const Color _kCard = Colors.white;
const Color _kTabActive = Color(0xFFB85C2A);
const Color _kTabInactive = Color(0xFFEEEBE8);

class MenuManagementView extends GetView<MenuManagementController> {
  const MenuManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TopBar(),
            const SizedBox(height: 8),
            _CategoryTabRow(),
            const SizedBox(height: 4),
            Expanded(child: _ItemList()),
          ],
        ),
      ),
      // FAB — rounded square shape to match screenshot
      floatingActionButton: _AddFab(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top bar  ── "🍴 Menu Management" + circle ⊕ icon (top right)
// ─────────────────────────────────────────────────────────────────────────────
class _TopBar extends GetView<MenuManagementController> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Row(
        children: [
          const Icon(Icons.restaurant, color: _kBrown, size: 26),
          const SizedBox(width: 10),
          const Text(
            'Menu Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const Spacer(),
          // Circle outlined + button (decorative, same action as FAB)
          GestureDetector(
            onTap: controller.openAddItemSheet,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _kBrown, width: 1.8),
              ),
              child: const Icon(Icons.add, color: _kBrown, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category tab row — horizontal scroll, "All Items" + categories + "+" tab
// ─────────────────────────────────────────────────────────────────────────────
class _CategoryTabRow extends GetView<MenuManagementController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cats = controller.categories;
      final selected = controller.selectedCategoryId.value;

      return SizedBox(
        height: 42,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            // "All Items" tab
            _CategoryChip(
              label: 'All Items',
              isSelected: selected == 'all',
              onTap: () => controller.selectCategory('all'),
            ),
            const SizedBox(width: 10),

            // Dynamic category tabs
            ...cats.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onLongPress: () =>
                        _showCategoryOptions(context, cat),
                    child: _CategoryChip(
                      label: cat.categoryName,
                      isSelected: selected == cat.categoryId,
                      onTap: () =>
                          controller.selectCategory(cat.categoryId),
                    ),
                  ),
                )),

            // "+" new category tab
            GestureDetector(
              onTap: controller.showAddCategoryDialog,
              child: Container(
                width: 42,
                height: 38,
                decoration: BoxDecoration(
                  color: _kTabInactive,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.add,
                    color: Color(0xFF888888), size: 20),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showCategoryOptions(
      BuildContext context, MenuCategoryModel cat) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.delete_outline, color: Colors.red),
              title: Text('Delete "${cat.categoryName}"'),
              onTap: () {
                Navigator.pop(context);
                controller.deleteCategory(cat);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: isSelected ? _kTabActive : _kTabInactive,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF555555),
            fontWeight:
                isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Item list  — vertical ListView, each item is a card
// ─────────────────────────────────────────────────────────────────────────────
class _ItemList extends GetView<MenuManagementController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value &&
          (controller.menu.value == null)) {
        return const Center(
          child: CircularProgressIndicator(color: _kBrown),
        );
      }

      final items = controller.filteredItems;

      if (items.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.restaurant_menu,
                  size: 60, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text(
                'No items yet',
                style: TextStyle(
                    color: Colors.grey.shade400, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: controller.openAddItemSheet,
                child: const Text('Add first item',
                    style: TextStyle(color: _kBrown)),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: _kBrown,
        onRefresh: controller.loadMenu,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, i) => _ItemCard(item: items[i]),
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single item card — exact layout from screenshot
// ─────────────────────────────────────────────────────────────────────────────
class _ItemCard extends GetView<MenuManagementController> {
  final MenuItemModel item;
  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEAE6), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // ── Top section: image + text ──────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Square image / placeholder
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 90,
                    height: 90,
                    child: _buildImage(),
                  ),
                ),
                const SizedBox(width: 14),

                // Name + price + description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name row + price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.itemName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '\$${item.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _kBrown,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ── Divider ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(
                height: 1,
                thickness: 1,
                color: Colors.grey.shade100,
              ),
            ),

            // ── Bottom section: Available toggle + edit/delete ────────
            Obx(() {
              // Read live from controller so toggle updates instantly
              final live = controller.menu.value?.items
                  .firstWhereOrNull((i) => i.itemId == item.itemId);
              final isAvailable = live?.isAvailable ?? item.isAvailable;

              return Row(
                children: [
                  // "Available" label
                  Text(
                    'Available',
                    style: TextStyle(
                      fontSize: 14,
                      color: isAvailable
                          ? const Color(0xFF1A1A1A)
                          : Colors.grey.shade400,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Toggle switch
                  GestureDetector(
                    onTap: () =>
                        controller.toggleAvailability(live ?? item),
                    child: _ToggleSwitch(isOn: isAvailable),
                  ),

                  const Spacer(),

                  // Edit icon
                  GestureDetector(
                    onTap: () =>
                        controller.openEditItemSheet(live ?? item),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Delete icon
                  GestureDetector(
                    onTap: () =>
                        controller.deleteItem(live ?? item),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (item.imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: item.imageUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) => _placeholder(),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() => Container(
        color: const Color(0xFFF0EDE9),
        child: Center(
          child: Icon(Icons.fastfood_outlined,
              size: 32, color: Colors.grey.shade300),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom toggle switch — matches the pill toggle in the screenshot
// ─────────────────────────────────────────────────────────────────────────────
class _ToggleSwitch extends StatelessWidget {
  final bool isOn;
  const _ToggleSwitch({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 46,
      height: 26,
      decoration: BoxDecoration(
        color: isOn ? _kBrown : const Color(0xFFDDD9D5),
        borderRadius: BorderRadius.circular(13),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAB — rounded square, matches screenshot bottom-right
// ─────────────────────────────────────────────────────────────────────────────
class _AddFab extends GetView<MenuManagementController> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: controller.openAddItemSheet,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: _kBrown,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _kBrown.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}