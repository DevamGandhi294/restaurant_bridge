import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';

class RevenueService extends GetxService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String _dateKey(String restaurantId, DateTime date) {
    return '${restaurantId}_${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<Map<String, dynamic>?> getTodayRevenue(String restaurantId) async {
    final key = _dateKey(restaurantId, DateTime.now());
    final doc = await _db
        .collection(AppConstants.dailyRevenue)
        .doc(key)
        .get();
    return doc.exists ? doc.data() : null;
  }

  Future<List<Map<String, dynamic>>> getWeeklyRevenue(
      String restaurantId) async {
    final now = DateTime.now();
    final docs = await Future.wait(
      List.generate(7, (i) {
        final date = now.subtract(Duration(days: i));
        final key = _dateKey(restaurantId, date);
        return _db
            .collection(AppConstants.dailyRevenue)
            .doc(key)
            .get();
      }),
    );
    return docs
        .where((d) => d.exists)
        .map((d) => d.data()!)
        .toList();
  }

  Future<List<Map<String, dynamic>>> getMonthlyRevenue(
      String restaurantId) async {
    final now = DateTime.now();
    final docs = await Future.wait(
      List.generate(30, (i) {
        final date = now.subtract(Duration(days: i));
        final key = _dateKey(restaurantId, date);
        return _db
            .collection(AppConstants.dailyRevenue)
            .doc(key)
            .get();
      }),
    );
    return docs
        .where((d) => d.exists)
        .map((d) => d.data()!)
        .toList();
  }

  double totalFromList(List<Map<String, dynamic>> data) {
    return data.fold(0.0, (sum, d) => sum + (d['total_revenue'] ?? 0));
  }
}