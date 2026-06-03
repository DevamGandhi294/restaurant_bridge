import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/menu_model.dart';
import '../../../data/models/order_item_model.dart';
import 'table_order_controller.dart';

// ── Colour tokens (matches screenshot) ───────────────────────────────────────
const _kBrown     = Color(0xFFB54A1A);
const _kOccupied  = Color(0xFFE07830);
const _kBg        = Color(0xFFF5F0EC);
const _kCard      = Color(0xFFFFFFFF);
const _kPreparing = Color(0xFFD63B2F); // red "PREPARING" pill

class TableOrderView extends GetView<TableOrderController> {
  const TableOrderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: _buildAppBar(context),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: _kBrown));
        }
        if (controller.errorMsg.isNotEmpty) {
          return _CenteredMsg(msg: controller.errorMsg.value);
        }
        return _OrderBody(controller: controller);
      }),
      // Bottom: Total + Send to Kitchen
      bottomNavigationBar: Obx(() {
        if (controller.errorMsg.isNotEmpty || controller.isLoading.value) {
          return const SizedBox(height: 1);
        }
        return _BottomBar(controller: controller);
      }),
    );
  }

  // ── AppBar — matches screenshot exactly ───────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _kBg,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: _kBrown, size: 20),
        onPressed: () => Get.back(),
      ),
      title: Obx(() => Text(
            controller.tableTitle,
            style: const TextStyle(
                color: _kBrown,
                fontWeight: FontWeight.w700,
                fontSize: 20),
          )),
      centerTitle: true,
      actions: [
        // "Note to Chef" button — blue pill like screenshot
        TextButton.icon(
          onPressed: () => _showChefMsgSheet(context),
          icon: const Icon(Icons.chat_bubble_outline,
              color: Colors.white, size: 16),
          label: const Text('Note to Chef',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFF2E7CF6),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
          ),
        ),
        // WiFi/connectivity icon on right
        const Padding(
          padding: EdgeInsets.only(right: 12, left: 6),
          child: Icon(Icons.wifi_tethering_rounded,
              color: Colors.black54, size: 20),
        ),
      ],
    );
  }

  void _showChefMsgSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChefMsgSheet(controller: controller),
    );
  }
}

// ── Order Body ────────────────────────────────────────────────────────────────
class _OrderBody extends StatelessWidget {
  final TableOrderController controller;
  const _OrderBody({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Current Order card ───────────────────────────────────────────
        _CurrentOrderCard(controller: controller),
        const SizedBox(height: 16),

        // ── Menu / category row ──────────────────────────────────────────
        // The order page also shows the inline menu (screenshot).
        // This reuses the MenuSelectView embedded, but per the screenshot
        // it is rendered inline. We replicate the category + items look.
        _InlineMenuSection(controller: controller),
      ]),
    );
  }
}

// ── Current Order Card ────────────────────────────────────────────────────────
class _CurrentOrderCard extends StatelessWidget {
  final TableOrderController controller;
  const _CurrentOrderCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final o = controller.order.value;
      if (o == null) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: _kCard, borderRadius: BorderRadius.circular(16)),
          child: const Center(
              child: Text('No active order',
                  style: TextStyle(color: Colors.grey))),
        );
      }

      return Container(
        decoration: BoxDecoration(
            color: _kCard, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
            child: Row(children: [
              const Text('Current Order',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87)),
              const Spacer(),
              _StatusPill(status: o.status),
            ]),
          ),

          const Divider(height: 1, thickness: 1),

          // Items
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: o.items.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, thickness: 1, indent: 16),
            itemBuilder: (_, i) =>
                _OrderItemTile(item: o.items[i], controller: controller),
          ),

          const Divider(height: 1, thickness: 1),

          // Action buttons: + Update | ✓ Served
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: controller.goAddOrUpdate,
                  icon: const Icon(Icons.add, size: 16, color: _kBrown),
                  label: const Text('Update',
                      style: TextStyle(
                          color: _kBrown, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _kBrown),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.canMarkServed && !controller.isMarkingServed.value
                      ? controller.markServed
                      : null,
                  icon: controller.isMarkingServed.value
                      ? const SizedBox(
                          width: 14, height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.check_circle_outline,
                          size: 16, color: Colors.white),
                  label: Text(
                      controller.isMarkingServed.value ? 'Saving…' : 'Served',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBrown,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      );
    });
  }
}

// ── Order Item Tile ───────────────────────────────────────────────────────────
class _OrderItemTile extends StatelessWidget {
  final OrderItemModel item;
  final TableOrderController controller;
  const _OrderItemTile({required this.item, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Qty label: "2x"
        Text(
          '${item.quantity}x',
          style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: Colors.black87),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.itemName,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
            if (item.specialNote.isNotEmpty)
              Text(item.specialNote,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic)),
          ]),
        ),
        // Price
        Text(
          '\$${item.totalPrice.toStringAsFixed(2)}',
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.black87),
        ),
        const SizedBox(width: 6),
        // Remove
        GestureDetector(
          onTap: () => controller.removeItem(item),
          child: const Icon(Icons.close, size: 16, color: Colors.grey),
        ),
      ]),
    );
  }
}

// ── Inline Menu Section (category tabs + item rows) ───────────────────────────
class _InlineMenuSection extends StatelessWidget {
  final TableOrderController controller;
  const _InlineMenuSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _CategoryBar(controller: controller),
      const SizedBox(height: 10),
      _ItemList(controller: controller),
    ]);
  }
}

// ── Category Bar ──────────────────────────────────────────────────────────────
class _CategoryBar extends StatelessWidget {
  final TableOrderController controller;
  const _CategoryBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final categories = controller.categories;
      if (categories.isEmpty) return const SizedBox.shrink();

      final cats = [
        const _CatEntry(id: '__all__', name: 'All Items'),
        ...categories.map((c) => _CatEntry(id: c.categoryId, name: c.categoryName)),
      ];

      return SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: cats.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final cat = cats[i];
            final sel = controller.selectedCatId.value == cat.id;
            return GestureDetector(
              onTap: () => controller.selectCategory(cat.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? _kOccupied : const Color(0xFFE8E0D8),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  cat.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : Colors.black54,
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

// ── Item List ─────────────────────────────────────────────────────────────────
class _ItemList extends StatelessWidget {
  final TableOrderController controller;
  const _ItemList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.currentMenuItems;
      if (items.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Text('No items in this category', style: TextStyle(color: Colors.grey)),
          ),
        );
      }
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) => _MenuItemCard(item: items[i], controller: controller),
      );
    });
  }
}

// ── Menu Item Card ────────────────────────────────────────────────────────────
class _MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final TableOrderController controller;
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
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
            child: SizedBox(
              width: 72, height: 80,
              child: Stack(children: [
                item.imageUrl.isNotEmpty
                    ? Image.network(item.imageUrl, width: 72, height: 80, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _ImagePlaceholder())
                    : _ImagePlaceholder(),
                if (item.description.toLowerCase().contains('special'))
                  Positioned(
                    top: 0, left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      color: _kOccupied,
                      child: const Text('SPECIAL', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
                    ),
                  ),
              ]),
            ),
          ),

          // ── Name + price ──────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  item.itemName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.description,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _kOccupied),
                ),
              ]),
            ),
          ),

          // ── Qty selector + Add ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: unavailable
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                    child: const Text('N/A', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  )
                : Obx(() {
                    final q = controller.getQty(item.itemId);
                    return Column(mainAxisSize: MainAxisSize.min, children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        _CircBtn(icon: Icons.remove, onTap: () => controller.decrement(item.itemId), active: q > 0),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text('$q', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87)),
                        ),
                        _CircBtn(icon: Icons.add, onTap: () => controller.increment(item.itemId), active: true),
                      ]),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: q > 0
                            ? () => _showNoteDialog(Get.context!, item.itemId)
                            : () => controller.increment(item.itemId),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                          decoration: BoxDecoration(color: _kOccupied, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            q > 0 ? 'Note' : 'Add',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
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
    final noteCtrl = TextEditingController(text: controller.notes[itemId] ?? '');
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text('Note for ${item.itemName}'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'e.g. No onions, extra spicy…'),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _kBrown),
            onPressed: () {
              controller.setNote(itemId, noteCtrl.text.trim());
              Get.back();
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72, height: 80,
      color: const Color(0xFFEEE8E2),
      child: const Icon(Icons.fastfood_outlined, size: 28, color: Color(0xFFCCC4BC)),
    );
  }
}

class _CircBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  const _CircBtn({required this.icon, required this.onTap, required this.active});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26, height: 26,
        decoration: BoxDecoration(
          color: active ? _kOccupied.withOpacity(0.15) : Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: active ? _kOccupied : Colors.grey),
      ),
    );
  }
}

// ── Status Pill ───────────────────────────────────────────────────────────────
class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  Color get _bg {
    switch (status) {
      case 'pending':   return _kOccupied;
      case 'preparing': return _kPreparing;
      case 'ready':     return Colors.green;
      case 'served':    return Colors.grey;
      case 'cancelled': return Colors.red;
      default:          return Colors.grey;
    }
  }

  String get _label => status.toUpperCase();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
          color: _bg, borderRadius: BorderRadius.circular(20)),
      child: Text(_label,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4)),
    );
  }
}

// ── Bottom Bar — "Total $X.XX  |  Send to Kitchen" ───────────────────────────
class _BottomBar extends StatelessWidget {
  final TableOrderController controller;
  const _BottomBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasContent = controller.order.value != null || controller.hasSelection;
      if (!hasContent) return const SizedBox.shrink();

      return Container(
        height: 78,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
        ),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Total',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              '₹${controller.total.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87),
            ),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: controller.isSendingKitchen.value
                    ? null
                    : controller.sendToKitchen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kBrown,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: controller.isSendingKitchen.value
                    ? const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.restaurant_menu,
                        color: Colors.white, size: 18),
                label: Text(
                  controller.isSendingKitchen.value
                      ? 'Sending…'
                      : 'Send to Kitchen',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

// ── Chef Message Sheet ────────────────────────────────────────────────────────
class _ChefMsgSheet extends StatelessWidget {
  final TableOrderController controller;
  const _ChefMsgSheet({required this.controller});

  static const _quickTags = [
    '🚨 Urgent',
    '⭐ Special Request',
    '⚠️ Allergy Alert',
    '⏱ Delay Okay',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: Container(
              width: 38, height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            const Text('Message Chef',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Colors.black87)),
            const Spacer(),
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _kBrown.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('T${controller.table?.tableNumber ?? "?"}',
                  style: const TextStyle(
                      color: _kBrown,
                      fontWeight: FontWeight.w700,
                      fontSize: 12)),
            )),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: _quickTags.map((tag) {
            return GestureDetector(
              onTap: () {
                controller.chefMsgCtrl.text = tag;
                controller.chefMsgCtrl.selection =
                    TextSelection.fromPosition(
                        TextPosition(offset: tag.length));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: _kBrown.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _kBrown.withOpacity(0.25)),
                ),
                child: Text(tag,
                    style: const TextStyle(
                        fontSize: 12,
                        color: _kBrown,
                        fontWeight: FontWeight.w500)),
              ),
            );
          }).toList()),
          const SizedBox(height: 12),
          TextField(
            controller: controller.chefMsgCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Type your message…',
              filled: true,
              fillColor: const Color(0xFFF5F0EC),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          Obx(() => SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: controller.isSendingChefMsg.value
                  ? null
                  : controller.sendChefMessage,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _kBrown,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              icon: controller.isSendingChefMsg.value
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded,
                      color: Colors.white, size: 18),
              label: Text(
                controller.isSendingChefMsg.value ? 'Sending…' : 'Send to Chef',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600),
              ),
            ),
          )),
        ]),
      ),
    );
  }
}

// ── helpers ───────────────────────────────────────────────────────────────────
class _CenteredMsg extends StatelessWidget {
  final String msg;
  const _CenteredMsg({required this.msg});
  @override
  Widget build(BuildContext context) => Center(
        child: Text(msg,
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center),
      );
}