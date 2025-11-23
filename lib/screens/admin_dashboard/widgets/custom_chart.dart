import 'package:flutter/material.dart';
import 'package:fyp_feedback_flow/screens/admin_dashboard/widgets/charts/pie_chart.dart';
import 'package:get/get.dart';

import '../controller/admin_dashboard_controller.dart';
import 'charts/bar_chart_widget.dart';
import 'charts/line_chart.dart';

Widget buildChart() {
  final controller = Get.find<AdminDashboardController>();
  final chartData = controller.getChartData();
  final title = controller.getChartTitle();

  if (chartData.isEmpty) {
    return Container(
      height: 600,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1F2937).withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No Data Available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please select data type and subtype to view chart',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Chart Header
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${controller.getXAxisLabel()} • ${controller.getYAxisLabel()}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Chart Type Indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getChartTypeColor(controller.selectedChartType),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              controller.getChartTypeLabel(controller.selectedChartType),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 20),

      // Chart Container
      Container(
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey.shade50,
        ),
        child: getChartWidget(chartData, title),
      ),

      const SizedBox(height: 16),

      // Chart Legend
      if (chartData.length <= 6) _buildChartLegend(chartData),
    ],
  );
}

Color _getChartTypeColor(String chartType) {
  switch (chartType) {
    case 'bar':
      return const Color(0xFF3B82F6);
    case 'line':
      return const Color(0xFF10B981);
    case 'pie':
      return const Color(0xFF8B5CF6);
    default:
      return const Color(0xFF6B7280);
  }
}

Widget _buildChartLegend(Map<String, int> data) {
  final entries = data.entries.toList();
  final total = data.values.fold(0, (sum, value) => sum + value);

  return Wrap(
    spacing: 12,
    runSpacing: 8,
    children:
        entries.map((entry) {
          final percentage = total > 0 ? (entry.value / total) * 100 : 0;

          Color getLegendColor(String label) {
            switch (label.toLowerCase()) {
              case 'positive':
                return const Color(0xFF10B981);
              case 'negative':
                return const Color(0xFFEF4444);
              case 'neutral':
                return const Color(0xFFF59E0B);
              default:
                final colors = [
                  const Color(0xFF3B82F6),
                  const Color(0xFF8B5CF6),
                  const Color(0xFF06B6D4),
                  const Color(0xFF84CC16),
                  const Color(0xFFF97316),
                ];
                return colors[entries.indexOf(entry) % colors.length];
            }
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: getLegendColor(entry.key).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: getLegendColor(entry.key).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: getLegendColor(entry.key),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${percentage.toStringAsFixed(1)}%)',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }).toList(),
  );
}

Widget getChartWidget(Map<String, int> data, String title) {
  final controller = Get.find<AdminDashboardController>();
  final isMobile = Get.width < 600;

  switch (controller.selectedChartType) {
    case 'bar':
      return SimpleBarChart(
        data: data,
        title: title,
        xAxisLabel: controller.getXAxisLabel(),
        yAxisLabel: controller.getYAxisLabel(),
        isMobile: isMobile,
      );
    case 'line':
      return EnhancedLineChart(
        data: data,
        title: title,
        xAxisLabel: controller.getXAxisLabel(),
        yAxisLabel: controller.getYAxisLabel(),
        isMobile: isMobile,
      );
    case 'pie':
      return EnhancedPieChart(data: data, title: title, isMobile: isMobile);
    default:
      return SimpleBarChart(
        data: data,
        title: title,
        xAxisLabel: controller.getXAxisLabel(),
        yAxisLabel: controller.getYAxisLabel(),
        isMobile: isMobile,
      );
  }
}
