import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'table_list_controller.dart';
import '../../../data/models/table_model.dart';
import '../../../widgets/custom_bottom_nav.dart';

// ── Colour tokens (matches screenshot palette) ────────────────────────────────
const _kBrown     = Color(0xFFB54A1A); // dark orange-brown — table numbers, title
const _kOccupied  = Color(0xFFE07830); // orange pill
const _kFree      = Color(0xFF3CA35A); // green pill
const _kBg        = Color(0xFFF5F0EC); // warm off-white background
const _kCard      = Color(0xFFFFFFFF);
const _kWaiting   = Color(0xFFD94A1A); // WAITING label colour

class TableListView extends GetView<TableListController> {
  const TableListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: _buildAppBar(),
      floatingActionButton: _buildFab(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: _kBrown));
        }
        if (controller.errorMsg.isNotEmpty) {
          return _CenteredMsg(msg: controller.errorMsg.value, icon: Icons.error_outline);
        }
        return Column(children: [
          _FloorFilterBar(controller: controller),
          Expanded(child: _TableGrid(controller: controller)),
        ]);
      }),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() => AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        titleSpacing: 0,
        title: Row(children: [
          const SizedBox(width: 16),
          const Icon(Icons.restaurant_menu, color: _kBrown, size: 22),
          const SizedBox(width: 8),
          const Text('Waiter',
              style: TextStyle(
                  color: _kBrown,
                  fontWeight: FontWeight.w700,
                  fontSize: 20)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {},
          ),
          Obx(() => controller.isMergeMode.value
              ? IconButton(
                  icon: const Icon(Icons.close, color: _kOccupied),
                  tooltip: 'Cancel Merge',
                  onPressed: controller.cancelMerge,
                )
              : IconButton(
                  icon: const Icon(Icons.tune, color: Colors.black87),
                  onPressed: () {},
                )),
          const SizedBox(width: 4),
        ],
      );

  // ── FAB ────────────────────────────────────────────────────────────────────
  Widget _buildFab() => FloatingActionButton(
        backgroundColor: _kBrown,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _showChefMsgSheet(Get.context!),
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 22),
      );

  void _showChefMsgSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChefMsgSheet(controller: controller),
    );
  }
}

// ── Floor Filter Bar ──────────────────────────────────────────────────────────
class _FloorFilterBar extends StatelessWidget {
  final TableListController controller;
  const _FloorFilterBar({required this.controller});

  static const _fallback = ['All Tables', 'Main Floor', 'Terrace'];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filters = controller.floorFilters.isEmpty
          ? _fallback
          : controller.floorFilters;
      return SizedBox(
        height: 54,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          itemCount: filters.length,
          itemBuilder: (_, i) {
            final label = filters[i];
            final selected = controller.selectedFloor.value == label;
            return GestureDetector(
              onTap: () => controller.selectFloor(label),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? _kBrown : const Color(0xFFE8E0D8),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : Colors.black54,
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

// ── Table Grid ────────────────────────────────────────────────────────────────
class _TableGrid extends StatelessWidget {
  final TableListController controller;
  const _TableGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tables = controller.filteredTables;
      if (tables.isEmpty) {
        return const _CenteredMsg(
            msg: 'No tables found', icon: Icons.table_restaurant_outlined);
      }
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.95,
        ),
        itemCount: tables.length,
        itemBuilder: (_, i) => _TableCard(
          table: tables[i],
          controller: controller,
        ),
      );
    });
  }
}

// ── Table Card ────────────────────────────────────────────────────────────────
class _TableCard extends StatelessWidget {
  final TableModel table;
  final TableListController controller;
  const _TableCard({required this.table, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final occupied  = table.isOccupied;
      final order     = controller.orderFor(table);
      final isSrc     = controller.mergeSource.value?.tableId == table.id;
      final mergeMode = controller.isMergeMode.value;
      final isTarget  = mergeMode && !isSrc && occupied;

      // Waiting = occupied + status pending for a long time (order present)
      final isWaiting = occupied &&
          order != null &&
          order.status == 'pending' &&
          DateTime.now().difference(table.occupiedSince ?? DateTime.now()).inMinutes >= 30;

      Color borderColor = Colors.transparent;
      double borderWidth = 1.5;
      if (isSrc) { borderColor = _kOccupied; borderWidth = 2.5; }
      else if (isTarget) { borderColor = _kBrown.withOpacity(0.5); borderWidth = 2; }
      else if (occupied) { borderColor = const Color(0xFFDDD5CC); }

      return GestureDetector(
        onTap: () => controller.onTableTap(table),
        onLongPress: occupied ? () => controller.onTableLongPress(table) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Row 1: number + status badge ──────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.tableLabel(table),
                      style: TextStyle(
                        fontSize: occupied ? 38 : 36,
                        fontWeight: FontWeight.w800,
                        color: occupied ? _kBrown : const Color(0xFFB0A89E),
                        height: 1.0,
                      ),
                    ),
                    const Spacer(),
                    _StatusPill(occupied: occupied),
                  ],
                ),

                // ── WAITING label (only for long-waiting occupied) ─────────
                if (isWaiting)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('WAITING',
                        style: const TextStyle(
                            color: _kWaiting,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5)),
                  ),

                const Spacer(),

                // ── Free table: chair icon ─────────────────────────────────
                if (!occupied)
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Icon(Icons.chair_outlined,
                            size: 30, color: Colors.grey.shade400),
                        const SizedBox(height: 3),
                        Text('READY',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5)),
                      ],
                    ),
                  ),

                // ── Occupied: items + time ─────────────────────────────────
                if (occupied) ...[
                  Row(children: [
                    const Icon(Icons.shopping_cart_outlined,
                        size: 14, color: Colors.black87),
                    const SizedBox(width: 5),
                    Text(
                      '${controller.itemCount(table)} Item${controller.itemCount(table) != 1 ? 's' : ''}',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87),
                    ),
                  ]),
                  const SizedBox(height: 3),
                  Row(children: [
                    Icon(Icons.access_time,
                        size: 13, color: Colors.grey.shade600),
                    const SizedBox(width: 5),
                    Text(
                      controller.timeAgo(table),
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ]),
                ],

                // ── Merge hint ─────────────────────────────────────────────
                if (isTarget)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(children: [
                      const Icon(Icons.merge_type,
                          size: 12, color: _kBrown),
                      const SizedBox(width: 3),
                      Text('Tap to merge here',
                          style: const TextStyle(
                              fontSize: 10,
                              color: _kBrown,
                              fontWeight: FontWeight.w600)),
                    ]),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// ── Status pill ───────────────────────────────────────────────────────────────
class _StatusPill extends StatelessWidget {
  final bool occupied;
  const _StatusPill({required this.occupied});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: occupied ? _kOccupied : _kFree,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        occupied ? 'OCCUPIED' : 'FREE',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ── Chef Message Bottom Sheet ─────────────────────────────────────────────────
class _ChefMsgSheet extends StatelessWidget {
  final TableListController controller;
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
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Handle
          Center(
            child: Container(
              width: 38, height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Message Chef',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Colors.black87)),
          const SizedBox(height: 4),
          Text('Quick note to the kitchen',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          const SizedBox(height: 14),

          // Quick tags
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
          const SizedBox(height: 14),

          // Text field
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
          const SizedBox(height: 14),

          // Send button
          Obx(() => SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: controller.isSendingMsg.value
                  ? null
                  : controller.sendChefMessage,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _kBrown,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              icon: controller.isSendingMsg.value
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              label: Text(
                controller.isSendingMsg.value ? 'Sending…' : 'Send to Chef',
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

// ── Helpers ───────────────────────────────────────────────────────────────────
class _CenteredMsg extends StatelessWidget {
  final String msg;
  final IconData icon;
  const _CenteredMsg({required this.msg, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 52, color: Colors.grey.shade300),
        const SizedBox(height: 10),
        Text(msg, style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
      ]),
    );
  }
}