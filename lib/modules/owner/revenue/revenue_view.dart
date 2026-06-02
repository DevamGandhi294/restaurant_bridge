import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'revenue_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  RevenueView  –  Owner Panel  (matches Cafe Bridge screenshot design)
// ─────────────────────────────────────────────────────────────────────────────

class RevenueView extends GetView<RevenueController> {
  const RevenueView({super.key});

  // Palette — sourced from screenshot
  static const Color _rust   = Color(0xFFBF3B2A);
  static const Color _orange = Color(0xFFE05A2B);
  static const Color _cream  = Color(0xFFF5F0EB);
  static const Color _white  = Colors.white;
  static const Color _dark   = Color(0xFF1C1C1E);
  static const Color _muted  = Color(0xFF8A8A8E);
  static const Color _border = Color(0xFFE0DDD8);
  static const Color _blue   = Color(0xFF3A7BD5);
  static const Color _green  = Color(0xFF2ECC71);
  static const Color _red    = Color(0xFFE74C3C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }
          return Column(
            children: [
              _AppBar(),
              Expanded(
                child: RefreshIndicator(
                  color: _orange,
                  backgroundColor: _white,
                  onRefresh: controller.loadAll,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sub-header
                        const Text('Revenue Dashboard',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _dark)),
                        const SizedBox(height: 2),
                        const Text(
                            'Real-time performance metrics and admin controls.',
                            style: TextStyle(fontSize: 12, color: _muted)),
                        const SizedBox(height: 12),
                        // Date + Export row
                        _DateExportRow(),
                        const SizedBox(height: 14),
                        // Today's Revenue
                        _TodayCard(c: controller),
                        const SizedBox(height: 10),
                        // Weekly Summary
                        _WeeklyCard(c: controller),
                        const SizedBox(height: 10),
                        // Monthly Projected
                        _MonthlyCard(c: controller),
                        const SizedBox(height: 10),
                        // Top Selling Items
                        _TopItemsCard(c: controller),
                        const SizedBox(height: 20),
                        // Enterprise Settings header
                        Row(children: [
                          const Icon(Icons.settings_outlined,
                              size: 20, color: _orange),
                          const SizedBox(width: 8),
                          const Text('Enterprise Settings',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: _dark)),
                        ]),
                        const SizedBox(height: 12),
                        // Cafe Identity
                        _SettingsSection(
                          label: 'CAFE IDENTITY',
                          children: [
                            _SettingsField(
                              label: 'Cafe Name',
                              controller: controller.restaurantNameController,
                              hint: 'Cafe Bridge Downtown',
                            ),
                            const SizedBox(height: 12),
                            _SettingsField(
                              label: 'Business Address',
                              controller: controller.addressController,
                              hint: '123 Espresso Lane, Suite 100',
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            _SettingsField(
                              label: 'Admin Password',
                              controller: controller.adminPasswordController,
                              hint: '••••••••••••',
                              obscureText: true,
                              showEye: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Billing & Tax
                        _SettingsSection(
                          label: 'BILLING & TAX',
                          children: [
                            Obx(() => _ToggleRow(
                                  label: 'Auto-generate Invoices',
                                  subtitle:
                                      'Send to customer email automatically',
                                  value: controller.invoiceWithGst.value,
                                  onChanged: (v) =>
                                      controller.invoiceWithGst.value = v,
                                )),
                            const SizedBox(height: 14),
                            Row(children: [
                              Expanded(
                                child: _SettingsField(
                                  label: 'GST / VAT %',
                                  controller:
                                      controller.gstPercentageController,
                                  hint: '5',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  suffix: '%',
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d+\.?\d{0,2}'))
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SettingsField(
                                  label: 'Service Charge %',
                                  controller:
                                      controller.serviceChargeController,
                                  hint: '10',
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  suffix: '%',
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d+\.?\d{0,2}'))
                                  ],
                                ),
                              ),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Table Configuration
                        _SettingsSection(
                          label: 'TABLE CONFIGURATION',
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _orange.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.table_restaurant,
                                      color: _orange, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text('Active Tables',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: _dark)),
                                    Obx(() => Text(
                                          '(${controller.activeTables.value})',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: _muted),
                                        )),
                                  ],
                                ),
                                const Spacer(),
                                OutlinedButton(
                                  onPressed: () {},
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _orange,
                                    side: const BorderSide(color: _orange),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                  ),
                                  child: const Text('Edit Floor\nPlan',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _SettingsField(
                              label: 'Total Tables',
                              controller: controller.totalTablesController,
                              hint: '24',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              helperText:
                                  'Updating this count will NOT delete existing table data.',
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Feedback
                        Obx(() {
                          if (controller.errorMessage.value.isNotEmpty) {
                            return _Banner(
                                message: controller.errorMessage.value,
                                isError: true);
                          }
                          if (controller.successMessage.value.isNotEmpty) {
                            return _Banner(
                                message: controller.successMessage.value,
                                isError: false);
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              // Bottom action bar — Discard + Save
              _BottomBar(c: controller),
            ],
          );
        }),
      ),
    );
  }
}

// ── App Bar ───────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: RevenueView._white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          // Cafe Bridge logo text
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                    text: '\u2714 Cafe\n',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: RevenueView._rust,
                        height: 1.1)),
                TextSpan(
                    text: 'Bridge',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: RevenueView._rust,
                        height: 1.1)),
              ],
            ),
          ),
          const Spacer(),
          // Protected Access badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: RevenueView._border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(children: [
              const Icon(Icons.lock_outline,
                  size: 14, color: RevenueView._muted),
              const SizedBox(width: 4),
              const Text('Protected\nAccess',
                  style: TextStyle(
                      fontSize: 10, color: RevenueView._muted)),
            ]),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: RevenueView._border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.wifi_tethering,
                size: 16, color: RevenueView._muted),
          ),
        ],
      ),
    );
  }
}

// ── Date + Export Row ─────────────────────────────────────────────────────────

class _DateExportRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December'
    ];
    final label = '${months[now.month - 1]} ${now.year}';
    return Row(children: [
      OutlinedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.calendar_today_outlined, size: 14),
        label: Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        style: OutlinedButton.styleFrom(
          foregroundColor: RevenueView._dark,
          side: const BorderSide(color: RevenueView._border),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      const SizedBox(width: 10),
      ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.download_rounded, size: 14,
            color: RevenueView._white),
        label: const Text('Export PDF',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: RevenueView._white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: RevenueView._orange,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
      ),
    ]);
  }
}

// ── Today Card ────────────────────────────────────────────────────────────────

class _TodayCard extends StatelessWidget {
  final RevenueController c;
  const _TodayCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFBF3B2A), Color(0xFFE05A2B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("TODAY'S REVENUE",
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70)),
              const SizedBox(height: 8),
              Obx(() => Text(
                    c.formatCurrency(c.todayRevenue.value),
                    style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5),
                  )),
              const SizedBox(height: 8),
              Obx(() {
                if (c.percentVsYesterday.value.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.percentPositive.value
                        ? Colors.white.withOpacity(0.18)
                        : Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    c.percentVsYesterday.value,
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w600),
                  ),
                );
              }),
            ],
          ),
          // Decorative trend icon
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.trending_up_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Weekly Card ───────────────────────────────────────────────────────────────

class _WeeklyCard extends StatelessWidget {
  final RevenueController c;
  const _WeeklyCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Summary',
              style: TextStyle(
                  fontSize: 13,
                  color: RevenueView._muted,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Obx(() => Text(
                c.formatCurrency(c.weeklyRevenue.value),
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: RevenueView._dark),
              )),
          const SizedBox(height: 10),
          Obx(() => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: c.monthlyGoalPercent,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE5E7EB),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      RevenueView._blue),
                ),
              )),
          const SizedBox(height: 6),
          Obx(() => Text(
                '${(c.monthlyGoalPercent * 100).toStringAsFixed(0)}% of monthly goal reached',
                style: const TextStyle(
                    fontSize: 12, color: RevenueView._muted),
              )),
        ],
      ),
    );
  }
}

// ── Monthly Card ──────────────────────────────────────────────────────────────

class _MonthlyCard extends StatelessWidget {
  final RevenueController c;
  const _MonthlyCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Monthly Projected',
              style: TextStyle(
                  fontSize: 13,
                  color: RevenueView._muted,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Obx(() => Text(
                c.formatCurrency(c.monthlyRevenue.value),
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: RevenueView._dark),
              )),
          const SizedBox(height: 8),
          // YoY chip — placeholder; wire to real data if available
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: RevenueView._red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.arrow_downward_rounded,
                    size: 12, color: RevenueView._red),
                SizedBox(width: 2),
                Text('-2% YoY',
                    style: TextStyle(
                        fontSize: 12,
                        color: RevenueView._red,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Top Items Card ────────────────────────────────────────────────────────────

class _TopItemsCard extends StatelessWidget {
  final RevenueController c;
  const _TopItemsCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Top Selling Items',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RevenueView._dark)),
              GestureDetector(
                onTap: () {},
                child: const Text('View All Sales',
                    style: TextStyle(
                        fontSize: 12,
                        color: RevenueView._orange,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Obx(() {
            if (c.topItems.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No sales data yet',
                    style: TextStyle(
                        color: RevenueView._muted, fontSize: 13)),
              );
            }
            return Column(
              children: c.topItems.asMap().entries.map((e) {
                final item = e.value;
                return _TopItemRow(
                  name: item['name'] as String? ?? '',
                  soldCount: item['sold_count'] as int? ?? 0,
                  price: (item['price'] as num? ?? 0).toDouble(),
                  imageUrl: item['image_url'] as String?,
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _TopItemRow extends StatelessWidget {
  final String name;
  final int soldCount;
  final double price;
  final String? imageUrl;
  const _TopItemRow(
      {required this.name,
      required this.soldCount,
      required this.price,
      this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: imageUrl != null
              ? Image.network(imageUrl!,
                  width: 52, height: 52, fit: BoxFit.cover)
              : Container(
                  width: 52,
                  height: 52,
                  color: const Color(0xFFF0EDE9),
                  child: const Icon(Icons.fastfood_outlined,
                      color: RevenueView._muted, size: 24)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: RevenueView._dark)),
              const SizedBox(height: 2),
              Text('$soldCount sold today',
                  style: const TextStyle(
                      fontSize: 12, color: RevenueView._muted)),
              Text('\$${price.toStringAsFixed(2)} ea',
                  style: const TextStyle(
                      fontSize: 12,
                      color: RevenueView._orange,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Settings Section ──────────────────────────────────────────────────────────

class _SettingsSection extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const _SettingsSection(
      {required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w700,
                  color: RevenueView._muted)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

// ── Settings Field ────────────────────────────────────────────────────────────

class _SettingsField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final int maxLines;
  final bool obscureText;
  final bool showEye;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? suffix;
  final String? helperText;

  const _SettingsField({
    required this.label,
    required this.controller,
    this.hint,
    this.maxLines = 1,
    this.obscureText = false,
    this.showEye = false,
    this.keyboardType,
    this.inputFormatters,
    this.suffix,
    this.helperText,
  });

  @override
  State<_SettingsField> createState() => _SettingsFieldState();
}

class _SettingsFieldState extends State<_SettingsField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
            style: const TextStyle(
                fontSize: 12,
                color: RevenueView._muted,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscure,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          style: const TextStyle(
              fontSize: 14,
              color: RevenueView._dark,
              fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(
                color: Color(0xFFBBBBBB), fontSize: 14),
            helperText: widget.helperText,
            helperStyle: const TextStyle(
                fontSize: 11, color: Color(0xFF2ECC71)),
            helperMaxLines: 2,
            filled: true,
            fillColor: const Color(0xFFFAF9F7),
            suffixText: widget.suffix,
            suffixStyle: const TextStyle(
                color: RevenueView._muted, fontSize: 14),
            suffixIcon: widget.showEye
                ? GestureDetector(
                    onTap: () => setState(() => _obscure = !_obscure),
                    child: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: RevenueView._muted),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: RevenueView._border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: RevenueView._border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                  color: RevenueView._orange, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Toggle Row ────────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow(
      {required this.label,
      required this.subtitle,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: RevenueView._dark)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 11, color: RevenueView._muted)),
        ]),
      ),
      Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: RevenueView._orange),
    ]);
  }
}

// ── Bottom Action Bar ─────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final RevenueController c;
  const _BottomBar({required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: RevenueView._white,
        border: Border(
            top: BorderSide(color: RevenueView._border)),
      ),
      child: Row(children: [
        Expanded(
          child: OutlinedButton(
            onPressed: c.discardChanges,
            style: OutlinedButton.styleFrom(
              foregroundColor: RevenueView._dark,
              side: const BorderSide(color: RevenueView._border),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Discard\nChanges',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Obx(() => ElevatedButton(
                onPressed:
                    c.isSaving.value ? null : c.saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RevenueView._orange,
                  disabledBackgroundColor:
                      RevenueView._orange.withOpacity(0.5),
                  foregroundColor: RevenueView._white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
                child: c.isSaving.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white))
                    : const Text('Save Settings',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
              )),
        ),
      ]),
    );
  }
}

// ── Feedback Banner ───────────────────────────────────────────────────────────

class _Banner extends StatelessWidget {
  final String message;
  final bool isError;
  const _Banner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final c = isError ? RevenueView._red : RevenueView._green;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: c.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withOpacity(0.25)),
      ),
      child: Row(children: [
        Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: c,
            size: 17),
        const SizedBox(width: 8),
        Expanded(
            child: Text(message,
                style: TextStyle(
                    color: c,
                    fontSize: 13,
                    fontWeight: FontWeight.w500))),
      ]),
    );
  }
}

// ── Shared white card wrapper ─────────────────────────────────────────────────

class _WhiteCard extends StatelessWidget {
  final Widget child;
  const _WhiteCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RevenueView._white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}