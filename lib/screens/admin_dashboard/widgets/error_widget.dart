import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/admin_dashboard_controller.dart';

Widget buildErrorWidget() {
  final controller = Get.find<AdminDashboardController>();
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 64, color: Colors.red),
        const SizedBox(height: 16),
        Text(
          'Error: ${controller.error}',
          style: const TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: controller.refreshData,
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}
