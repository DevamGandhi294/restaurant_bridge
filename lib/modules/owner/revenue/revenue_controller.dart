import 'package:cafebridge/data/services/firebase_service.dart';
import 'package:cafebridge/data/services/revenue_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RevenueController extends GetxController {
  final RevenueService _revenueService = Get.find<RevenueService>();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  // ── Revenue observables ──────────────────────────────────────────────────
  final RxDouble todayRevenue = 0.0.obs;
  final RxInt todayOrderCount = 0.obs;
  final RxDouble todayGstCollected = 0.0.obs;
  final RxDouble weeklyRevenue = 0.0.obs;
  final RxDouble monthlyRevenue = 0.0.obs;
  final RxDouble monthlyGoal = 150000.0.obs; // can be loaded from settings
  final RxString percentVsYesterday = ''.obs;   // e.g. "+12.5%"
  final RxBool percentPositive = true.obs;

  // ── Top selling items ────────────────────────────────────────────────────
  final RxList<Map<String, dynamic>> topItems =
      <Map<String, dynamic>>[].obs;

  // ── Settings observables ─────────────────────────────────────────────────
  final RxBool invoiceWithGst = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final RxInt activeTables = 0.obs;

  // ── Text controllers ─────────────────────────────────────────────────────
  late TextEditingController gstPercentageController;
  late TextEditingController serviceChargeController;
  late TextEditingController restaurantNameController;
  late TextEditingController addressController;
  late TextEditingController totalTablesController;
  late TextEditingController adminPasswordController;

  // ── Internal ─────────────────────────────────────────────────────────────
  String _restaurantId = '';
  Map<String, dynamic> _restaurantDoc = {};

  @override
  void onInit() {
    super.onInit();
    _initControllers();
    // Resolve restaurantId from FirebaseService then load everything
    _restaurantId = _firebaseService.currentRestaurantId ?? '';
    loadAll();
  }

  @override
  void onClose() {
    gstPercentageController.dispose();
    serviceChargeController.dispose();
    restaurantNameController.dispose();
    addressController.dispose();
    totalTablesController.dispose();
    adminPasswordController.dispose();
    super.onClose();
  }

  void _initControllers() {
    gstPercentageController = TextEditingController();
    serviceChargeController = TextEditingController();
    restaurantNameController = TextEditingController();
    addressController = TextEditingController();
    totalTablesController = TextEditingController();
    adminPasswordController = TextEditingController();
  }

  // ── Public ───────────────────────────────────────────────────────────────

  Future<void> loadAll() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      await Future.wait([
        _loadRevenue(),
        _loadRestaurantSettings(),
      ]);
    } catch (e) {
      errorMessage.value = 'Failed to load data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ── Revenue loading ──────────────────────────────────────────────────────

  Future<void> _loadRevenue() async {
    if (_restaurantId.isEmpty) return;

    // Fetch today, weekly, monthly in parallel
    final results = await Future.wait([
      _revenueService.getTodayRevenue(_restaurantId),
      _revenueService.getWeeklyRevenue(_restaurantId),
      _revenueService.getMonthlyRevenue(_restaurantId),
    ]);

    final todayData = results[0] as Map<String, dynamic>?;
    final weeklyData = results[1] as List<Map<String, dynamic>>;
    final monthlyData = results[2] as List<Map<String, dynamic>>;

    // Today
    if (todayData != null) {
      todayRevenue.value =
          (todayData['total_revenue'] as num? ?? 0).toDouble();
      todayOrderCount.value =
          (todayData['order_count'] as num? ?? 0).toInt();
      todayGstCollected.value =
          (todayData['gst_collected'] as num? ?? 0).toDouble();

      // Yesterday comparison
      _computeYesterdayDelta(todayData);
    } else {
      todayRevenue.value = 0;
      todayOrderCount.value = 0;
      todayGstCollected.value = 0;
      percentVsYesterday.value = '';
    }

    // Weekly & Monthly totals via RevenueService.totalFromList
    weeklyRevenue.value = _revenueService.totalFromList(weeklyData);
    monthlyRevenue.value = _revenueService.totalFromList(monthlyData);

    // Top items — aggregated from weekly data
    _buildTopItems(weeklyData);
  }

  void _computeYesterdayDelta(Map<String, dynamic> todayData) {
    final todayAmt = (todayData['total_revenue'] as num? ?? 0).toDouble();
    final yesterdayAmt =
        (todayData['yesterday_revenue'] as num? ?? 0).toDouble();
    if (yesterdayAmt == 0) {
      percentVsYesterday.value = '';
      return;
    }
    final pct = ((todayAmt - yesterdayAmt) / yesterdayAmt) * 100;
    percentPositive.value = pct >= 0;
    percentVsYesterday.value =
        '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}% from yesterday';
  }

  /// Aggregates item sales across the provided day documents.
  void _buildTopItems(List<Map<String, dynamic>> days) {
    final Map<String, Map<String, dynamic>> aggregated = {};
    for (final day in days) {
      final items =
          (day['top_items'] as List<dynamic>? ?? []);
      for (final raw in items) {
        final item = Map<String, dynamic>.from(raw as Map);
        final name = item['name'] as String? ?? '';
        if (name.isEmpty) continue;
        if (!aggregated.containsKey(name)) {
          aggregated[name] = Map<String, dynamic>.from(item)
            ..['sold_count'] = 0;
        }
        aggregated[name]!['sold_count'] =
            (aggregated[name]!['sold_count'] as int) +
                (item['sold_count'] as num? ?? 0).toInt();
      }
    }
    final sorted = aggregated.values.toList()
      ..sort((a, b) =>
          (b['sold_count'] as int).compareTo(a['sold_count'] as int));
    topItems.value = sorted.take(3).toList();
  }

  // ── Settings loading ─────────────────────────────────────────────────────

  Future<void> _loadRestaurantSettings() async {
    final doc = await _firebaseService.getRestaurantDocument();
    if (doc == null) return;

    _restaurantId = doc['id'] as String? ?? _restaurantId;
    _restaurantDoc = Map<String, dynamic>.from(doc as Map<String, dynamic>);

    restaurantNameController.text = doc['name'] as String? ?? '';
    addressController.text = doc['address'] as String? ?? '';
    totalTablesController.text =
        (doc['totalTables'] as num? ?? 0).toString();
    gstPercentageController.text =
        (doc['gstPercentage'] as num? ?? 5).toString();
    serviceChargeController.text =
        (doc['serviceCharge'] as num? ?? 10).toString();
    invoiceWithGst.value = doc['invoiceWithGst'] as bool? ?? true;
    activeTables.value = (doc['activeTables'] as num? ?? 0).toInt();
    monthlyGoal.value =
        (doc['monthlyGoal'] as num? ?? 150000).toDouble();
  }

  // ── Settings save ────────────────────────────────────────────────────────

  Future<void> saveSettings() async {
    errorMessage.value = '';
    successMessage.value = '';

    isSaving.value = true;
    try {
      final updatedData = {
        ..._restaurantDoc,
        'name': restaurantNameController.text.trim(),
        'address': addressController.text.trim(),
        'gstPercentage':
            double.tryParse(gstPercentageController.text.trim()) ?? 5.0,
        'serviceCharge':
            double.tryParse(serviceChargeController.text.trim()) ?? 10.0,
        'invoiceWithGst': invoiceWithGst.value,
        // Only the numeric count — does NOT touch the tables subcollection
        'totalTables':
            int.tryParse(totalTablesController.text.trim()) ?? 0,
        if (adminPasswordController.text.trim().isNotEmpty)
          'ownerPassword': adminPasswordController.text.trim(),
      };

      await _firebaseService.updateRestaurant(
        restaurantId: _restaurantId,
        data: updatedData,
      );

      adminPasswordController.clear();
      successMessage.value = 'Settings saved successfully!';
      _clearSuccessAfterDelay();
    } catch (e) {
      errorMessage.value = 'Failed to save: $e';
    } finally {
      isSaving.value = false;
    }
  }

  void discardChanges() {
    _loadRestaurantSettings();
    errorMessage.value = '';
    successMessage.value = '';
  }

  void _clearSuccessAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      successMessage.value = '';
    });
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  double get monthlyGoalPercent {
    if (monthlyGoal.value == 0) return 0;
    return (monthlyRevenue.value / monthlyGoal.value).clamp(0.0, 1.0);
  }

  String formatCurrency(double amount) =>
      '\$${amount.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}';
}

