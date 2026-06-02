import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import '../../widgets/custom_bottom_nav.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Palette
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const bg = Color(0xFFF5F5F5);
  static const white = Color(0xFFFFFFFF);
  static const orangeDark = Color(0xFFB84A1A); // waiter button
  static const chefDark = Color(0xFF3D3D3D);   // chef button
  static const orange = Color(0xFFD4541A);      // headings & appbar title
  static const blue = Color(0xFF1565C0);        // occupied underline / pending text
  static const green = Color(0xFF2E7D32);       // free underline / ready text
  static const amber = Color(0xFFE65100);       // preparing text
  static const grey = Color(0xFF616161);        // served text
  static const label = Color(0xFF9E9E9E);       // card sub-labels
  static const divider = Color(0xFFEEEEEE);
  static const sectionIcon = Color(0xFFD4541A);
}

// ─────────────────────────────────────────────────────────────────────────────
//  HomeView
// ─────────────────────────────────────────────────────────────────────────────
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoadingRestaurant.value) {
          return const Center(
            child: CircularProgressIndicator(color: _C.orange),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Quick Actions ──────────────────────────────────────────────
              _SectionHeader(
                icon: Icons.bolt_rounded,
                label: 'Quick Actions',
              ),
              const SizedBox(height: 10),
              _ActionButton(
                label: 'Waiter Page',
                subtitle: 'Waitlist & Service',
                icon: Icons.room_service_rounded,
                color: _C.orangeDark,
                onTap: controller.goToWaiterPage,
              ),
              const SizedBox(height: 10),
              _ActionButton(
                label: 'Chef Page',
                subtitle: 'Kitchen Monitor',
                icon: Icons.restaurant_rounded,
                color: _C.chefDark,
                onTap: controller.goToChefPage,
              ),
              const SizedBox(height: 24),

              // ── Table Capacity ─────────────────────────────────────────────
              _SectionHeader(
                icon: Icons.grid_view_rounded,
                label: 'Table Capacity',
              ),
              const SizedBox(height: 10),
              Obx(() => controller.totalTables.value == 0
                  ? _EmptyState(
                      icon: Icons.table_restaurant_outlined,
                      message: 'No tables added yet',
                    )
                  : Column(
                      children: [
                        _TableCard(
                          label: 'TOTAL TABLES',
                          value: controller.totalTables.value,
                          valueColor: _C.orange,
                          barColor: _C.label,
                        ),
                        const SizedBox(height: 10),
                        _TableCard(
                          label: 'OCCUPIED',
                          value: controller.occupiedTables.value,
                          valueColor: _C.blue,
                          barColor: _C.blue,
                        ),
                        const SizedBox(height: 10),
                        _TableCard(
                          label: 'FREE',
                          value: controller.freeTables.value,
                          valueColor: _C.green,
                          barColor: _C.green,
                        ),
                      ],
                    )),
              const SizedBox(height: 24),

              // ── Order Pipeline ─────────────────────────────────────────────
              _SectionHeader(
                icon: Icons.receipt_long_rounded,
                label: 'Order Pipeline',
              ),
              const SizedBox(height: 10),
              Obx(() => GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.45,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _OrderCard(
                        label: 'Pending',
                        value: controller.pendingOrders.value,
                        icon: Icons.access_time_rounded,
                        color: _C.blue,
                        bgColor: const Color(0xFFF0F4FF),
                      ),
                      _OrderCard(
                        label: 'Preparing',
                        value: controller.preparingOrders.value,
                        icon: Icons.restaurant_menu_rounded,
                        color: _C.amber,
                        bgColor: const Color(0xFFFFF8F0),
                      ),
                      _OrderCard(
                        label: 'Ready',
                        value: controller.readyOrders.value,
                        icon: Icons.notifications_active_outlined,
                        color: _C.green,
                        bgColor: const Color(0xFFF0FBF0),
                      ),
                      _OrderCard(
                        label: 'Served',
                        value: controller.servedToday.value,
                        icon: Icons.check_circle_outline_rounded,
                        color: _C.grey,
                        bgColor: _C.white,
                      ),
                    ],
                  )),
              const SizedBox(height: 24),

              // ── Promo Banner ───────────────────────────────────────────────
              _PromoBanner(),
              const SizedBox(height: 12),

              // ── Service Quality ────────────────────────────────────────────
              // _ServiceQualityCard(),
            ],
          ),
        );
      }),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _C.white,
      elevation: 0.5,
      shadowColor: Colors.black12,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 14,
      title: Obx(() => Row(
            children: [
              _RestaurantLogo(logoUrl: controller.restaurantLogoUrl.value),
              const SizedBox(width: 8),
              Text(
                controller.restaurantName.value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _C.orange,
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              _LiveChip(isConnected: controller.isConnected.value),
              const SizedBox(width: 8),
              const Icon(Icons.wifi_rounded, color: Color(0xFF888888), size: 20),
              const SizedBox(width: 6),
            ],
          )),
    );
  }
}
// ─────────────────────────────────────────────────────────────────────────────
//  Section Header  ⚡ Quick Actions / ⊞ Table Capacity
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: _C.sectionIcon),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A),
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Restaurant Logo
// ─────────────────────────────────────────────────────────────────────────────
class _RestaurantLogo extends StatelessWidget {
  final String logoUrl;
  const _RestaurantLogo({required this.logoUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E6),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl.isNotEmpty
          ? Image.network(logoUrl, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.restaurant, size: 16, color: _C.orange))
          : const Icon(Icons.restaurant, size: 16, color: _C.orange),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Live Chip  • Live
// ─────────────────────────────────────────────────────────────────────────────
class _LiveChip extends StatefulWidget {
  final bool isConnected;
  const _LiveChip({required this.isConnected});

  @override
  State<_LiveChip> createState() => _LiveChipState();
}

class _LiveChipState extends State<_LiveChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 850))
      ..repeat(reverse: true);
    _fade =
        Tween<double>(begin: 0.2, end: 1.0).animate(CurvedAnimation(
      parent: _anim,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor =
        widget.isConnected ? const Color(0xFF4CAF50) : const Color(0xFFEF5350);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: dotColor.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _fade,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: dotColor.withOpacity(0.5),
                      blurRadius: 4,
                      spreadRadius: 1)
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            widget.isConnected ? 'Live' : 'Offline',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: dotColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Quick Action Button
// ─────────────────────────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.white24,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white70, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Table Capacity Card — full width, label + big number + colored underline
// ─────────────────────────────────────────────────────────────────────────────
class _TableCard extends StatelessWidget {
  final String label;
  final int value;
  final Color valueColor;
  final Color barColor;
  const _TableCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _C.label,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              '$value',
              key: ValueKey(value),
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: valueColor,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Colored underline bar (left-aligned, ~80px wide like the design)
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 72,
              height: 3.5,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Order Pipeline Card — label top-left, icon top-right, padded count bottom-left
// ─────────────────────────────────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color bgColor;
  const _OrderCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  String _padded(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey(value),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 5,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const Spacer(),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const Spacer(),
            Text(
              _padded(value),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: color,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Promo Banner — dark image overlay with headline text
// ─────────────────────────────────────────────────────────────────────────────
class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          // Background — deep brown/restaurant atmosphere color
          Container(
            height: 120,
            width: double.infinity,
            color: const Color(0xFF3B1F0A),
            child: Opacity(
              opacity: 0.45,
              child: Image.asset(
                'assets/images/restaurant_bg.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF5C2E0A),
                ),
              ),
            ),
          ),
          // Text overlay
          Container(
            height: 120,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Bridge the Gap\nBetween Floor and\nKitchen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Optimize your service with real-time tracking.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Service Quality Card — blue card, star rating, percentage
// ─────────────────────────────────────────────────────────────────────────────
class _ServiceQualityCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF5B8DEF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFF1A3A6B), size: 36),
          const SizedBox(height: 8),
          const Text(
            'Service Quality',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              return Icon(
                i < 4 ? Icons.star_rounded : Icons.star_half_rounded,
                color: Colors.white,
                size: 20,
              );
            }),
          ),
          const SizedBox(height: 6),
          const Text(
            '92% Positive Feedback Today',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Empty State
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: _C.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 5,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: const Color(0xFFBDBDBD)),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFAAAAAA),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}