import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/menu_model.dart';
import 'menu_select_controller.dart';

// ── Colour tokens — matches waiterpage.png ────────────────────────────────────
const _kBrown     = Color(0xFFB54A1A);
const _kOrange    = Color(0xFFE07830);
const _kBg        = Color(0xFFF5F0EC);
const _kCard      = Color(0xFFFFFFFF);

class MenuSelectView extends GetView<MenuSelectController> {
  const MenuSelectView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoadingMenu.value) {
          return const Center(
              child: CircularProgressIndicator(color: _kBrown));
        }
        if (controller.errorMsg.isNotEmpty) {
          return _CenteredMsg(msg: controller.errorMsg.value);
        }
        if (controller.menu.value == null) {
          return const _CenteredMsg(msg: 'Menu not available');
        }
        return _MenuBody(controller: controller);
      }),
      // Bottom bar: total + confirm
      bottomNavigationBar: Obx(() {
        if (!controller.hasSelection) return const SizedBox.shrink();
        return _BottomBar(controller: controller);
      }),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _kBg,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: _kBrown, size: 20),
        onPressed: () => Get.back(),
      ),
      title: Obx(() => Text(
            'Add Items · T${controller.table.tableNumber}',
            style: const TextStyle(
                color: _kBrown,
                fontWeight: FontWeight.w700,
                fontSize: 18),
          )),
      centerTitle: false,
    );
  }
}

// ── Menu Body ─────────────────────────────────────────────────────────────────
class _MenuBody extends StatelessWidget {
  final MenuSelectController controller;
  const _MenuBody({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _CategoryBar(controller: controller),
      Expanded(
        child: Obx(() => _ItemList(
              items: controller.currentItems,
              controller: controller,
            )),
      ),
    ]);
  }
}

// ── Category Bar — horizontal scroll pills (matches screenshot) ───────────────
class _CategoryBar extends StatelessWidget {
  final MenuSelectController controller;
  const _CategoryBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // "All Items" prepended
      final cats = [
        _CatEntry(id: '__all__', name: 'All Items'),
        ...controller.categories.map(
            (c) => _CatEntry(id: c.categoryId, name: c.categoryName)),
      ];

      return SizedBox(
        height: 46,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          itemCount: cats.length,
          itemBuilder: (_, i) {
            final cat      = cats[i];
            final selected = controller.selectedCatId.value == cat.id;
            return GestureDetector(
              onTap: () => controller.selectCategory(cat.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 5),
                decoration: BoxDecoration(
                  color: selected
                      ? _kOrange
                      : const Color(0xFFE8E0D8),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  cat.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color:
                        selected ? Colors.white : Colors.black54,
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

class _CatEntry {
  final String id;
  final String name;
  const _CatEntry({required this.id, required this.name});
}

// ── Item List — one row per item (matches screenshot card style) ──────────────
class _ItemList extends StatelessWidget {
  final List<MenuItemModel> items;
  final MenuSelectController controller;
  const _ItemList({required this.items, required this.controller});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _CenteredMsg(msg: 'No items in this category');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 110),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) =>
          _MenuItemCard(item: items[i], controller: controller),
    );
  }
}

// ── Menu Item Card ────────────────────────────────────────────────────────────
class _MenuItemCard extends StatelessWidget {
  final MenuItemModel       item;
  final MenuSelectController controller;
  const _MenuItemCard({required this.item, required this.controller});

  @override
  Widget build(BuildContext context) {
    final unavailable = !item.isAvailable;
    return Opacity(
      opacity: unavailable ? 0.45 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(children: [
          // ── Thumbnail ─────────────────────────────────────────────────
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(14)),
            child: SizedBox(
              width: 72,
              height: 80,
              child: Stack(children: [
                item.imageUrl.isNotEmpty
                    ? Image.network(
                        item.imageUrl,
                        width: 72,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _ImagePlaceholder(),
                      )
                    : _ImagePlaceholder(),
                // SPECIAL badge overlay
                if (item.description.toLowerCase().contains('special'))
                  Positioned(
                    top: 0, left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      color: _kOrange,
                      child: const Text('SPECIAL',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
              ]),
            ),
          ),

          // ── Name + price ──────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                  item.itemName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black87),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.description,
                    style: TextStyle(
                        fontSize: 11, color: Colors.grey.shade500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _kOrange),
                ),
              ]),
            ),
          ),

          // ── Qty selector + Add ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: unavailable
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('N/A',
                        style: TextStyle(
                            color: Colors.grey, fontSize: 12)),
                  )
                : Obx(() {
                    final q = controller.getQty(item.itemId);
                    return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      // − qty + row
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        _CircBtn(
                          icon: Icons.remove,
                          onTap: () =>
                              controller.decrement(item.itemId),
                          active: q > 0,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8),
                          child: Text(
                            '$q',
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87),
                          ),
                        ),
                        _CircBtn(
                          icon: Icons.add,
                          onTap: () =>
                              controller.increment(item.itemId),
                          active: true,
                        ),
                      ]),
                      const SizedBox(height: 6),
                      // "Add" button (orange, enabled when qty > 0)
                      GestureDetector(
                        onTap: q > 0
                            ? () => _showNoteDialog(
                                Get.context!, item.itemId)
                            : () =>
                                controller.increment(item.itemId),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 6),
                          decoration: BoxDecoration(
                            color: _kOrange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            q > 0 ? 'Note' : 'Add',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13),
                          ),
                        ),
                      ),
                    ]);
                  }),
          ),
        ]),
      ),
    );
  }

  void _showNoteDialog(BuildContext ctx, String itemId) {
    final noteCtrl = TextEditingController(
        text: controller.notes[itemId] ?? '');
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text('Note for ${item.itemName}'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'e.g. No onions, extra spicy…',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: _kBrown),
            onPressed: () {
              controller.setNote(itemId, noteCtrl.text.trim());
              Get.back();
            },
            child: const Text('Save',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Small circular +/- button ─────────────────────────────────────────────────
class _CircBtn extends StatelessWidget {
  final IconData   icon;
  final VoidCallback onTap;
  final bool       active;
  const _CircBtn(
      {required this.icon, required this.onTap, required this.active});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: active
              ? _kOrange.withOpacity(0.15)
              : Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            size: 15,
            color: active ? _kOrange : Colors.grey),
      ),
    );
  }
}

// ── Bottom Bar: total + "Send to Kitchen" ────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final MenuSelectController controller;
  const _BottomBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      decoration: const BoxDecoration(
        color: _kCard,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
        boxShadow: [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Cart rows (max 3 visible)
        ...controller.cartRows.take(3).map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _kOrange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text('${r.qty}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _kOrange)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(r.name,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                ),
                Text('\$${(r.price * r.qty).toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            )),
        if (controller.cartRows.length > 3)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '+${controller.cartRows.length - 3} more item(s)',
              style: TextStyle(
                  fontSize: 11, color: Colors.grey.shade500),
            ),
          ),

        const SizedBox(height: 8),

        // Total row + confirm button
        Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Total',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
            Text(
              '\$${controller.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87),
            ),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Obx(() => SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: controller.isConfirming.value
                        ? null
                        : controller.confirmOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kBrown,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: controller.isConfirming.value
                        ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white))
                        : const Icon(Icons.restaurant_menu,
                            color: Colors.white, size: 18),
                    label: Text(
                      controller.isConfirming.value
                          ? 'Saving…'
                          : controller.existingOrder != null
                              ? 'Update Order'
                              : 'Send to Kitchen',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                )),
          ),
        ]),
      ]),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
class _ImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72, height: 80,
      color: const Color(0xFFEEE8E2),
      child: const Icon(Icons.fastfood_outlined,
          size: 28, color: Color(0xFFCCC4BC)),
    );
  }
}

class _CenteredMsg extends StatelessWidget {
  final String msg;
  const _CenteredMsg({required this.msg, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.menu_book_outlined,
            size: 52, color: Colors.grey.shade300),
        const SizedBox(height: 10),
        Text(msg,
            style: TextStyle(
                color: Colors.grey.shade400, fontSize: 14)),
      ]),
    );
  }
}