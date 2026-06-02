import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'chef_controller.dart';
import '../../widgets/custom_bottom_nav.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Palette  –  warm light theme matching the screenshot
// ─────────────────────────────────────────────────────────────────────────────

class _P {
  // Page / card
  static const bg       = Color(0xFFF5F0EA);
  static const card     = Color(0xFFFFFFFF);

  // Brand
  static const brand    = Color(0xFFB85C2A);
  static const brandBg  = Color(0xFFF5EDE6);

  // Status colours
  static const blue     = Color(0xFF2563EB);
  static const blueBg   = Color(0xFFEBF2FF);
  static const green    = Color(0xFF16A34A);
  static const greenBg  = Color(0xFFECFDF5);
  static const red      = Color(0xFFDC2626);
  static const redBg    = Color(0xFFFEF2F2);
  static const orange   = Color(0xFFEA580C);  // urgent accent

  // Text
  static const textH    = Color(0xFF1A1A1A);
  static const textS    = Color(0xFF6B7280);
  static const textMuted= Color(0xFF9CA3AF);

  // Misc
  static const border      = Color(0xFFE5E7EB);
  static const divider     = Color(0xFFF3F4F6);
  static const checkBorder = Color(0xFFD1D5DB);
}

// ─────────────────────────────────────────────────────────────────────────────
// Root view
// ─────────────────────────────────────────────────────────────────────────────

class ChefView extends GetView<ChefController> {
  const ChefView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _P.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopBar(),
            const SizedBox(height: 14),
            _ViewToggle(),
            const SizedBox(height: 10),
            _StatsRow(),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(
                () => controller.viewMode.value == ChefViewMode.tableView
                    ? const _TableView()
                    : const _ItemView(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top Bar  ·  "Kitchen Display"  +  LIVE  +  signal/volume icons
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends GetView<ChefController> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Chef icon
          const Icon(Icons.soup_kitchen_rounded, color: _P.brand, size: 26),
          const SizedBox(width: 10),

          // Two-line title
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Kitchen',
                  style: TextStyle(
                      color: _P.brand,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.1)),
              Text('Display',
                  style: TextStyle(
                      color: _P.brand,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.1)),
            ],
          ),

          const Spacer(),

          // ── LIVE pill ──────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _P.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _P.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() => AnimatedOpacity(
                      opacity: controller.isBlinking.value ? 1.0 : 0.2,
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: _P.red, shape: BoxShape.circle),
                      ),
                    )),
                const SizedBox(width: 5),
                const Text('LIVE',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _P.textH,
                        letterSpacing: 0.4)),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // WiFi / signal
          _iconBox(Icons.wifi_tethering_rounded),
          const SizedBox(width: 8),

          // Volume
          _iconBox(Icons.volume_up_outlined),
        ],
      ),
    );
  }

  Widget _iconBox(IconData icon) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _P.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _P.border),
        ),
        child: Icon(icon, size: 18, color: _P.textS),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// View Toggle  ·  pill with filled active side
// ─────────────────────────────────────────────────────────────────────────────

class _ViewToggle extends GetView<ChefController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final mode = controller.viewMode.value;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: _P.card,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _P.border),
          ),
          child: Row(
            children: [
              _ToggleTab(
                label: 'Table View',
                selected: mode == ChefViewMode.tableView,
                onTap: () => controller.setViewMode(ChefViewMode.tableView),
              ),
              _ToggleTab(
                label: 'Item View',
                selected: mode == ChefViewMode.itemView,
                onTap: () => controller.setViewMode(ChefViewMode.itemView),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ToggleTab(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: selected ? _P.brand : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _P.textS,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stats Row  ·  Avg Prep  |  Served
// ─────────────────────────────────────────────────────────────────────────────

class _StatsRow extends GetView<ChefController> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          // Avg Prep card
          Expanded(
            child: Obx(() => _StatCard(
                  icon: Icons.timer_outlined,
                  iconColor: _P.brand,
                  label: 'Avg Prep:',
                  value: controller.avgPrepTime,
                )),
          ),
          const SizedBox(width: 10),
          // Served card
          Expanded(
            child: Obx(() => _StatCard(
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: _P.blue,
                  label: 'Served:',
                  value: '${controller.servedCount}',
                )),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  const _StatCard(
      {required this.icon,
      required this.iconColor,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: _P.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _P.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 12,
                      color: _P.textS,
                      fontWeight: FontWeight.w500)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 17,
                      color: _P.textH,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TABLE VIEW
// ─────────────────────────────────────────────────────────────────────────────

class _TableView extends GetView<ChefController> {
  const _TableView();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final orders = controller.orders;
      if (orders.isEmpty) return const _EmptyState();
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 36),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) => _OrderCard(order: orders[i]),
      );
    });
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────

class _OrderCard extends GetView<ChefController> {
  final ActiveOrder order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final isUrgent   = order.isUrgent;
    final isPreparing = order.status == OrderStatus.preparing;
    final isReady    = order.status == OrderStatus.ready;

    // Left accent stripe color
    final stripeColor = isUrgent
        ? _P.orange
        : isPreparing
            ? _P.blue
            : _P.border;

    return Container(
      decoration: BoxDecoration(
        color: _P.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _P.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // ── Colored left stripe ───────────────────────────────────────
          Positioned(
            left: 0, top: 0, bottom: 0,
            child: Container(width: 4, color: stripeColor),
          ),

          // ── Card content ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header row ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 14, 14, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Table label
                      Text(
                        order.tableLabel,
                        style: TextStyle(
                          color: isUrgent ? _P.orange : _P.brand,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Order # and pax
                      Expanded(
                        child: Text(
                          'Order #${order.orderNumber} • ${order.pax} Pax',
                          style: const TextStyle(
                              fontSize: 12.5, color: _P.textS),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Elapsed timer
                      Obx(() {
                        final elapsed =
                            controller.elapsedTimes[order.id] ??
                                DateTime.now().difference(order.createdAt);
                        final mins = elapsed.inMinutes
                            .toString()
                            .padLeft(2, '0');
                        final secs = (elapsed.inSeconds % 60)
                            .toString()
                            .padLeft(2, '0');
                        final overdue = elapsed.inMinutes >= 15;
                        return Text(
                          '$mins:$secs',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: overdue ? _P.red : _P.textH,
                            fontFeatures: const [
                              FontFeature.tabularFigures()
                            ],
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      // Status pill
                      _StatusPill(status: order.status),
                    ],
                  ),
                ),

                // ── Thin divider ──────────────────────────────────────
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  child: Divider(height: 1, color: _P.divider),
                ),

                // ── Items ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 14, 12),
                  child: Column(
                    children: order.items.asMap().entries.map((e) {
                      final item = e.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Qty
                            SizedBox(
                              width: 30,
                              child: Text(
                                '${item.qty}x',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: item.isDone
                                      ? _P.textMuted
                                      : _P.brand,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            // Name + allergy note + variant
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: item.isDone
                                          ? _P.textMuted
                                          : _P.textH,
                                      decoration: item.isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      decorationColor: _P.textMuted,
                                    ),
                                  ),
                                  // Allergy / note in red
                                  if (item.notes != null &&
                                      item.notes!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(
                                            Icons.warning_amber_rounded,
                                            size: 12,
                                            color: _P.red),
                                        const SizedBox(width: 3),
                                        Flexible(
                                          child: Text(
                                            item.notes!.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: _P.red,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  // Variant in italic grey
                                  if (item.variant != null &&
                                      item.variant!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.variant!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _P.textS,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Per-item checkbox
                            GestureDetector(
                              onTap: () =>
                                  controller.toggleItemCheck(order, item),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: item.isDone
                                      ? _P.blue
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: item.isDone
                                        ? _P.blue
                                        : _P.checkBorder,
                                    width: 1.5,
                                  ),
                                ),
                                child: item.isDone
                                    ? const Icon(Icons.check,
                                        size: 13, color: Colors.white)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // ── Action buttons ────────────────────────────────────
                if (!isReady)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 0, 14, 14),
                    child: _ActionButtons(order: order),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action Buttons ────────────────────────────────────────────────────────────

class _ActionButtons extends GetView<ChefController> {
  final ActiveOrder order;
  const _ActionButtons({required this.order});

  @override
  Widget build(BuildContext context) {
    final isPreparing = order.status == OrderStatus.preparing;

    // PREPARING → single full-width "Mark Ready" button
    if (isPreparing) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => controller.advanceOrderStatus(order),
          icon: const Icon(Icons.done_all_rounded, size: 17,
              color: Colors.white),
          label: const Text('Mark Ready'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _P.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
            textStyle: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    // NEW  → "Preparing" (filled)  +  "Ready" (outlined)
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => controller.advanceOrderStatus(order),
            style: ElevatedButton.styleFrom(
              backgroundColor: _P.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
              textStyle: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700),
            ),
            child: const Text('Preparing'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton(
            onPressed: () => controller.markOrderReady(order),
            style: OutlinedButton.styleFrom(
              foregroundColor: _P.blue,
              side: const BorderSide(color: _P.blue, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700),
            ),
            child: const Text('Ready'),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ITEM VIEW  ·  all-table aggregation
// ─────────────────────────────────────────────────────────────────────────────

class _ItemView extends GetView<ChefController> {
  const _ItemView();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.aggregatedItems;
      if (items.isEmpty) return const _EmptyState();
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 36),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _AggItemCard(item: items[i]),
      );
    });
  }
}

class _AggItemCard extends GetView<ChefController> {
  final AggregatedItem item;
  const _AggItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final done = item.isDone;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFFAFAFA) : _P.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: done ? _P.divider : _P.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Big qty badge ────────────────────────────────────────────
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: done ? _P.divider : _P.blueBg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              '${item.totalQty}x',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: done ? _P.textMuted : _P.blue,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // ── Name + avg prep + table chips ────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Item name
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: done ? _P.textMuted : _P.textH,
                    decoration:
                        done ? TextDecoration.lineThrough : null,
                    decorationColor: _P.textMuted,
                  ),
                ),
                const SizedBox(height: 4),

                // Avg prep time
                Row(
                  children: [
                    Icon(Icons.timer_outlined,
                        size: 12,
                        color: done ? _P.textMuted : _P.textS),
                    const SizedBox(width: 3),
                    Text(
                      'Avg ${item.avgPrepMinutes}m to prepare',
                      style: TextStyle(
                          fontSize: 11,
                          color: done ? _P.textMuted : _P.textS),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Table chips
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: item.tableLabels.map((t) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: done ? _P.divider : _P.blueBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        t,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: done ? _P.textMuted : _P.blue,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // ── Checkbox ─────────────────────────────────────────────────
          GestureDetector(
            onTap: () => controller.toggleItemDone(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? _P.blue : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: done ? _P.blue : _P.checkBorder,
                  width: 1.8,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Nav ────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_outlined, label: 'Home', active: false,
              onTap: () => Get.offAllNamed('/home')),
          _NavItem(icon: Icons.person_outline, label: 'Waiter', active: false,
              onTap: () => Get.toNamed('/waiter/tables')),
          _NavItem(icon: Icons.outdoor_grill_outlined, label: 'Chef', active: true,
              onTap: () {}),
          _NavItem(icon: Icons.account_circle_outlined, label: 'Profile', active: false,
              onTap: () => Get.toNamed('/profile')),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label,
      required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Re-using the _kOccupied colour from waiter screen, which is close to brand orange
    const activeColor = Color(0xFFE07830);
    return GestureDetector(
      onTap: onTap,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (active)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(24)),
            child: Icon(icon, color: Colors.white, size: 22),
          )
        else
          Icon(icon, color: Colors.grey.shade500, size: 24),
        if (!active) ...[
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: 11, color: Colors.grey.shade500)),
        ],
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Pill
// ─────────────────────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final OrderStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      OrderStatus.newOrder  => ('NEW',       _P.red,     Colors.white),
      OrderStatus.preparing => ('PREPARING', _P.blueBg,  _P.blue),
      OrderStatus.ready     => ('READY',     _P.greenBg, _P.green),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_rounded,
              size: 52, color: _P.textMuted.withOpacity(0.45)),
          const SizedBox(height: 14),
          Text(
            'Waiting for orders...',
            style: TextStyle(
              fontSize: 15,
              color: _P.textMuted.withOpacity(0.65),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Messages Bottom Sheet  (accessible via your nav or FAB)
// ─────────────────────────────────────────────────────────────────────────────

class MessagesSheet extends GetView<ChefController> {
  const MessagesSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const MessagesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: _P.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  color: _P.border,
                  borderRadius: BorderRadius.circular(2)),
            ),
            // Sheet title
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Row(
                children: [
                  Icon(Icons.chat_bubble_outline_rounded,
                      color: _P.brand, size: 18),
                  SizedBox(width: 8),
                  Text('Waiter Messages',
                      style: TextStyle(
                          color: _P.textH,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const Divider(height: 1, color: _P.border),

            // Messages list
            Expanded(
              child: Obx(() {
                final msgs = controller.messages;
                if (msgs.isEmpty) {
                  return const Center(
                    child: Text('No messages',
                        style: TextStyle(color: _P.textS, fontSize: 14)),
                  );
                }
                return ListView.separated(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  itemCount: msgs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _MessageTile(msg: msgs[i]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageTile extends GetView<ChefController> {
  final WaiterMessage msg;
  const _MessageTile({required this.msg});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!msg.isRead) controller.markMessageAsRead(msg.id);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: msg.isUrgent
              ? _P.redBg
              : msg.isRead
                  ? const Color(0xFFFAFAFA)
                  : _P.blueBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: msg.isUrgent
                ? _P.red.withOpacity(0.3)
                : msg.isRead
                    ? _P.border
                    : _P.blue.withOpacity(0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Table tag
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: _P.blueBg,
                  borderRadius: BorderRadius.circular(6)),
              child: Text('T${msg.tableNumber}',
                  style: const TextStyle(
                      color: _P.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.text,
                    style: TextStyle(
                      color: msg.isRead ? _P.textS : _P.textH,
                      fontSize: 13,
                      fontWeight:
                          msg.isRead ? FontWeight.normal : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      if (msg.isUrgent) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: _P.red,
                              borderRadius: BorderRadius.circular(4)),
                          child: const Text('URGENT',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(_fmt(msg.sentAt),
                          style: const TextStyle(
                              color: _P.textS, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),

            // Unread dot
            if (!msg.isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                    color: _P.blue, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}