import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/admin_dashboard_controller.dart';
import 'custom_chart.dart';
import 'stats_card.dart';

Widget buildDashboardContent() {
  final controller = Get.find<AdminDashboardController>();
  final stats = controller.stats!;

  return SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Header
        _buildWelcomeHeader(),
        const SizedBox(height: 24),

        // Stats Overview Cards
        _buildStatsGrid(stats),
        const SizedBox(height: 28),

        // Analytics Section
        _buildAnalyticsSection(controller),
      ],
    ),
  );
}

Widget _buildWelcomeHeader() {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF2563EB).withValues(alpha: 0.3),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.analytics_outlined,
            color: Colors.white,
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analytics Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Real-time insights and performance metrics',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildStatsGrid(dynamic stats) {
  return GridView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
    ),
    children: [
      StatsCard(
        title: 'Total Feedbacks',
        value: stats.totalFeedbacks.toString(),
        color: Colors.white,
        icon: Icons.feedback_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      StatsCard(
        title: 'Positive',
        value: stats.positiveFeedbacks.toString(),
        color: Colors.white,
        icon: Icons.thumb_up_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF34D399)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      StatsCard(
        title: 'Negative',
        value: stats.negativeFeedbacks.toString(),
        color: Colors.white,
        icon: Icons.thumb_down_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFF87171)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      StatsCard(
        title: 'Total Users',
        value: stats.totalUsers.toString(),
        color: Colors.white,
        icon: Icons.people_outline,
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ],
  );
}

Widget _buildAnalyticsSection(AdminDashboardController controller) {
  return Container(
    padding: const EdgeInsets.all(0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: Color(0xFF2563EB),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Data Analytics',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),

        // Control Cards
        _buildControlCard(
          title: 'Data Type',
          child: _buildDataTypeSelector(controller),
        ),
        const SizedBox(height: 16),

        if (controller.availableSubTypes.isNotEmpty)
          _buildControlCard(
            title: controller.getSubTypeLabel(controller.selectedDataType),
            child: _buildSubTypeSelector(controller),
          ),

        if (controller.availableSubTypes.isNotEmpty) const SizedBox(height: 16),

        _buildControlCard(
          title: 'Visualization',
          child: _buildChartTypeSelector(controller),
        ),
        const SizedBox(height: 24),

        // Chart Display
        _buildChartSection(controller),
      ],
    ),
  );
}

Widget _buildControlCard({required String title, required Widget child}) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(alpha: 0.1),
          blurRadius: 15,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(color: Colors.grey.shade100),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

Widget _buildDataTypeSelector(AdminDashboardController controller) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: DropdownButton<String>(
      value: controller.selectedDataType,
      isExpanded: true,
      underline: const SizedBox(),
      icon: const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF6B7280)),
      items:
          controller.dataTypes.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  controller.getDataTypeLabel(type),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            );
          }).toList(),
      onChanged: (value) {
        if (value != null) controller.setDataType(value);
      },
    ),
  );
}

Widget _buildSubTypeSelector(AdminDashboardController controller) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: DropdownButton<String>(
      value:
          controller.selectedSubType.isNotEmpty
              ? controller.selectedSubType
              : null,
      isExpanded: true,
      underline: const SizedBox(),
      icon: const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF6B7280)),
      items:
          controller.availableSubTypes.map((subtype) {
            return DropdownMenuItem(
              value: subtype,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  subtype,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            );
          }).toList(),
      onChanged: (value) {
        if (value != null) controller.setSubType(value);
      },
    ),
  );
}

Widget _buildChartTypeSelector(AdminDashboardController controller) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: DropdownButton<String>(
      value: controller.selectedChartType,
      isExpanded: true,
      underline: const SizedBox(),
      icon: const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF6B7280)),
      items:
          controller.chartTypes.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  controller.getChartTypeLabel(type),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
            );
          }).toList(),
      onChanged: (value) {
        if (value != null) controller.setChartType(value);
      },
    ),
  );
}

Widget _buildChartSection(AdminDashboardController controller) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(alpha: 0.1),
          blurRadius: 15,
          offset: const Offset(0, 4),
        ),
      ],
      border: Border.all(color: Colors.grey.shade100),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.show_chart_rounded,
                color: Color(0xFF10B981),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Visualization',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        buildChart(),
      ],
    ),
  );
}
