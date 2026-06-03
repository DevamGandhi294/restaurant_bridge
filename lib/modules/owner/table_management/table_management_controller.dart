import 'dart:async';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/models/table_model.dart';
import '../../../data/services/firebase_service.dart';

class TableManagementController extends GetxController {
  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final _box = GetStorage();

  final RxList<TableModel> tables = <TableModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMsg = ''.obs;
  final RxBool isProcessing = false.obs;

  StreamSubscription? _tablesSub;

  String get restaurantId => _box.read<String>('restaurant_id') ?? '';

  @override
  void onInit() {
    super.onInit();
    _listenTables();
  }

  @override
  void onClose() {
    _tablesSub?.cancel();
    super.onClose();
  }

  void _listenTables() {
    if (restaurantId.isEmpty) {
      errorMsg.value = 'Restaurant not configured.';
      isLoading.value = false;
      return;
    }
    _tablesSub?.cancel();
    _tablesSub = _firebaseService.tablesStream(restaurantId).listen((data) {
      // Sort tables by table_number to ensure correct display order
      data.sort((a, b) => a.tableNumber.compareTo(b.tableNumber));
      tables.value = data;
      isLoading.value = false;
    }, onError: (e) {
      errorMsg.value = 'Failed to load tables: $e';
      isLoading.value = false;
    });
  }

  /// Public method to re-trigger table loading (safe to call from view)
  void refreshTables() {
    isLoading.value = true;
    errorMsg.value = '';
    _listenTables();
  }

  Future<void> addTable() async {
    if (isProcessing.value) return;
    isProcessing.value = true;
    try {
      await _firebaseService.addTableToRestaurant(restaurantId);
      Get.snackbar('Success', 'Table added successfully.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Could not add table: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> removeTable(TableModel table) async {
    if (isProcessing.value) return;
    if (table.isOccupied) {
      Get.snackbar('Blocked', 'Cannot delete an occupied table.', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isProcessing.value = true;
    try {
      await _firebaseService.removeTableFromRestaurant(restaurantId, table.tableNumber);
      Get.snackbar('Success', 'Table removed successfully.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Could not remove table: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }
}
