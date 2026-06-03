import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'table_management_controller.dart';

class TableManagementView extends GetView<TableManagementController> {
  const TableManagementView({super.key});

  // Theme colors
  static const Color _primary = Color(0xFFB85C2A);
  static const Color _bg = Color(0xFFF5F2EF);
  static const Color _card = Color(0xFFFFFFFF);
  static const Color _textH = Color(0xFF1A1A1A);
  static const Color _textS = Color(0xFF777777);
  static const Color _border = Color(0xFFEEE8E2);
  static const Color _occupied = Color(0xFFE07830);
  static const Color _free = Color(0xFF3CA35A);

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized (fenix: true lazy-put)
    final _ = controller;
    // If the controller finished loading previously but has no data, re-trigger
    if (!controller.isLoading.value && controller.tables.isEmpty && controller.errorMsg.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.refreshTables();
      });
    }
    
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: const Text(
          'Table Management',
          style: TextStyle(
            color: _textH,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textH, size: 18),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: _primary, strokeWidth: 2.5),
          );
        }
        if (controller.errorMsg.isNotEmpty) {
          return Center(
            child: Text(controller.errorMsg.value, style: const TextStyle(color: Colors.red)),
          );
        }

        final items = controller.tables;
        final isProcessing = controller.isProcessing.value;

        return Column(
          children: [
            // Header stats & Add button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              width: double.infinity,
              color: _card,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Tables',
                        style: TextStyle(fontSize: 14, color: _textS, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${items.length}',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _primary),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: isProcessing ? null : controller.addTable,
                    icon: isProcessing 
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Table', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  )
                ],
              ),
            ),
            
            // Table List
            Expanded(
              child: items.isEmpty 
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.table_restaurant_outlined, size: 52, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text('No tables found', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final table = items[index];
                  final isOccupied = table.isOccupied;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _border),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isOccupied ? const Color(0xFFFFF0EA) : const Color(0xFFF7EDE4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${table.tableNumber}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: isOccupied ? _occupied : _primary,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        'Table ${table.tableNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: _textH),
                      ),
                      subtitle: Row(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isOccupied ? _occupied : _free,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isOccupied ? 'OCCUPIED' : 'FREE',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                        onPressed: isOccupied || isProcessing
                            ? () {
                                if (isOccupied) {
                                  Get.snackbar('Cannot Delete', 'Table ${table.tableNumber} is currently occupied.', snackPosition: SnackPosition.BOTTOM);
                                }
                              }
                            : () => controller.removeTable(table),
                        tooltip: isOccupied ? 'Cannot delete occupied table' : 'Delete Table',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
