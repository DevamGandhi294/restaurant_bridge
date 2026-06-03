import 'package:cafebridge/data/models/restaurant_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'profile_controller.dart';
import '../../widgets/custom_bottom_nav.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  // ─── Palette ───────────────────────────────────────────────────────────────
  static const Color _primary = Color(0xFFB85C2A);
  static const Color _primaryDark = Color(0xFF8C3E18);
  static const Color _bg = Color(0xFFF5F2EF);
  static const Color _card = Color(0xFFFFFFFF);
  static const Color _textH = Color(0xFF1A1A1A);
  static const Color _textS = Color(0xFF777777);
  static const Color _border = Color(0xFFEEE8E2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: _primary,
              strokeWidth: 2.5,
            ),
          );
        }
        if (controller.hasError.value || controller.restaurant.value == null) {
          return _buildErrorState();
        }
        return _buildBody(context);
      }),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 3),
    );
  }

  Widget _buildBody(BuildContext context) {
    final r = controller.restaurant.value!;
    return CustomScrollView(
      slivers: [
        // ── App Bar ──────────────────────────────────────────────────────────
        SliverAppBar(
          pinned: true,
          backgroundColor: _card,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: Colors.black12,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 18, color: _textH),
            onPressed: () => Get.back(),
          ),
          title: Row(
            children: [
              const Icon(Icons.restaurant_menu_rounded,
                  color: _primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Cafe Bridge',
                style: TextStyle(
                  color: _primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.wifi_tethering_rounded,
                  color: _textS, size: 22),
              onPressed: () {},
            ),
          ],
        ),

        SliverToBoxAdapter(
          child: Column(
            children: [
              // ── Profile Card ────────────────────────────────────────────
              _buildProfileCard(r),
              const SizedBox(height: 12),

              // ── GST + Phone Row ─────────────────────────────────────────
              _buildGstPhoneRow(r),
              const SizedBox(height: 12),

              // ── Registration Date ───────────────────────────────────────
              _buildRegistrationCard(),
              const SizedBox(height: 12),

              // ── Subscription Card ───────────────────────────────────────
              _buildSubscriptionCard(r),
              const SizedBox(height: 12),

              // ── Owner Access ────────────────────────────────────────────
              _buildOwnerAccessSection(),
              const SizedBox(height: 24),

              // ── Logout ──────────────────────────────────────────────────
              _buildLogoutButton(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }

  // ── Profile Card ────────────────────────────────────────────────────────────
  Widget _buildProfileCard(RestaurantModel restaurant) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _border, width: 2),
              color: const Color(0xFFF7EDE4),
            ),
            child: ClipOval(
              child: restaurant.logoUrl.isNotEmpty
                  ? Image.network(
                      restaurant.logoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _logoFallback(),
                    )
                  : _logoFallback(),
            ),
          ),
          const SizedBox(height: 14),

          // Name
          Text(
            restaurant.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _primary,
              letterSpacing: 0.1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),

          // Address
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: _textS),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  restaurant.address,
                  style: const TextStyle(
                      fontSize: 13, color: _textS, height: 1.45),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _badge('Premium Outlet',
                  bg: const Color(0xFFFFF0EA),
                  text: const Color(0xFFB85C2A)),
              const SizedBox(width: 8),
              _badge(
                  'Active Since ${restaurant.createdAt.year}',
                  bg: const Color(0xFFEAF3FF),
                  text: const Color(0xFF3A7BD5)),
            ],
          ),
          const SizedBox(height: 16),

          // Edit Profile Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.onEditProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text(
                'Edit Profile',
                style:
                    TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _logoFallback() {
    return Container(
      color: const Color(0xFFF7EDE4),
      child: const Icon(Icons.storefront_outlined,
          color: _primary, size: 36),
    );
  }

  Widget _badge(String label,
      {required Color bg, required Color text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w500, color: text)),
    );
  }

  // ── GST + Phone Row ──────────────────────────────────────────────────────────
  Widget _buildGstPhoneRow(RestaurantModel restaurant) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GST card (wider)
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_outlined,
                          size: 18, color: _primary),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF5EA),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Verified',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'GST NUMBER',
                    style: TextStyle(
                      fontSize: 10,
                      color: _textS,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.gstNumber.isEmpty
                        ? 'Not Set'
                        : restaurant.gstNumber,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _textH,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Phone card (narrower)
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 18, color: _primary),
                      const SizedBox(width: 6),
                      // Copy button
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(
                              ClipboardData(text: restaurant.phone));
                          Get.snackbar('Copied', 'Phone number copied.',
                              snackPosition: SnackPosition.BOTTOM,
                              duration: const Duration(seconds: 2),
                              margin: const EdgeInsets.all(16),
                              borderRadius: 10,
                              backgroundColor: Colors.black87,
                              colorText: Colors.white);
                        },
                        child: const Icon(Icons.copy_outlined,
                            size: 14, color: _textS),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'PRIMARY\nCONTACT',
                    style: TextStyle(
                      fontSize: 10,
                      color: _textS,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.phone.isEmpty ? 'N/A' : restaurant.phone,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: _textH,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Registration Date ────────────────────────────────────────────────────────
  Widget _buildRegistrationCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.calendar_month_outlined, size: 20, color: _textS),
          const SizedBox(height: 10),
          const Text(
            'REGISTRATION DATE',
            style: TextStyle(
              fontSize: 10,
              color: _textS,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            controller.formattedRegistration,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _textH,
            ),
          ),
        ],
      ),
    );
  }

  // ── Subscription Card ────────────────────────────────────────────────────────
  Widget _buildSubscriptionCard(RestaurantModel restaurant) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                controller.planDisplayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Your subscription is active. Next billing cycle starts in '
            '${controller.daysUntilExpiry} days for '
            '${restaurant.totalTables} terminals.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: controller.onManageSubscription,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _primary,
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Manage Subscription',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Owner Access ─────────────────────────────────────────────────────────────
  Widget _buildOwnerAccessSection() {
    return Column(
      children: [
        // Section label
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: const [
              Expanded(child: Divider(color: Color(0xFFDDD8D2))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'OWNER ACCESS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _textS,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Expanded(child: Divider(color: Color(0xFFDDD8D2))),
            ],
          ),
        ),

        // Revenue & Settings tile
        _ownerTile(
          icon: Icons.bar_chart_rounded,
          title: 'Revenue & Settings',
          subtitle: 'Analytics, tax rules, and system config',
          onTap: controller.onRevenueSettingsTap,
        ),
        const SizedBox(height: 1),

        // Menu Management tile
        _ownerTile(
          icon: Icons.edit_note_rounded,
          title: 'Menu Management',
          subtitle: 'Update items, pricing, and availability',
          onTap: controller.onMenuManagementTap,
        ),
        const SizedBox(height: 1),

        // Table Management tile
        _ownerTile(
          icon: Icons.table_restaurant_rounded,
          title: 'Table Management',
          subtitle: 'Add, remove, and manage tables',
          onTap: controller.onTableManagementTap,
        ),
      ],
    );
  }

  /// Subtle tile — styled as a utility list item, not an admin panel.
  Widget _ownerTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: _primary.withOpacity(0.06),
          highlightColor: _primary.withOpacity(0.03),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EDE4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: _primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textH,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                            fontSize: 12, color: _textS, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: _textS, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Logout ───────────────────────────────────────────────────────────────────
  Widget _buildLogoutButton() {
    return TextButton.icon(
      onPressed: controller.logout,
      icon: Icon(Icons.logout_rounded, size: 18, color: _primary),
      label: Text(
        'Sign Out from All Devices',
        style: TextStyle(
          color: _primary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: TextButton.styleFrom(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }

  // ── Error State ───────────────────────────────────────────────────────────────
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 18),
            const Text(
              'Couldn\'t load profile',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _textH),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your connection and try again.',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: controller.loadRestaurantData,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}