import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
      bottomNavigationBar: Obx(() => _BottomBar(controller: controller)),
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
        Obx(() => _CurrentOrderCard(controller: controller)),
        const SizedBox(height: 16),

        // ── Menu / category row ──────────────────────────────────────────
        // The order page also shows the inline menu (screenshot).
        // This reuses the MenuSelectView embedded, but per the screenshot
        // it is rendered inline. We replicate the category + items look.
        Obx(() => _InlineMenuSection(controller: controller)),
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
              child: Obx(() => ElevatedButton.icon(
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
                  )),
            ),
          ]),
        ),
      ]),
    );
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
// Shown below the Current Order card in the screenshot.
// The full menu-select logic lives in MenuSelectController / View;
// here we just show a compact version matching the screenshot layout.
class _InlineMenuSection extends StatelessWidget {
  final TableOrderController controller;
  const _InlineMenuSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    // Category pills
    const cats = ['All Items', 'Starters', 'Main Course'];
    // The full interactive menu lives on the MenuSelectView page; this section
    // is a visual entry point. Tapping any tab goes to menu-select filtered.
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Category row
      SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: cats.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final sel = i == 0;
            return GestureDetector(
              onTap: controller.goAddOrUpdate,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: sel ? _kOccupied : const Color(0xFFE8E0D8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(cats[i],
                    style: TextStyle(
                        color: sel ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 10),

      // Placeholder rows (tapping navigates to full menu-select)
      // In a real render the menu comes from MenuSelectController.
      // We show skeleton-style "tap to add" card instead of hardcoded rows.
      GestureDetector(
        onTap: controller.goAddOrUpdate,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(children: [
            const Icon(Icons.add_circle_outline, color: _kBrown),
            const SizedBox(width: 12),
            const Text('Tap to browse and add menu items',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ]),
        ),
      ),
    ]);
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
    final o = controller.order.value;
    if (o == null) return const SizedBox.shrink();

    return Container(
      height: 78,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(children: [
        // Total
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Total',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            '\$${controller.total.toStringAsFixed(2)}',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.black87),
          ),
        ]),
        const SizedBox(width: 14),

        // Send to Kitchen button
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
              child: Text('T${controller.table.tableNumber}',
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