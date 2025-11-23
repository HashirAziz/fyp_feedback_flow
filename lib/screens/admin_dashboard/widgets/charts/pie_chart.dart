import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class EnhancedPieChart extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final bool isMobile;

  const EnhancedPieChart({
    super.key,
    required this.data,
    required this.title,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final total = data.values.fold(0, (sum, value) => sum + value);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sections:
                    entries.asMap().entries.map((entry) {
                      final item = entry.value;
                      final percentage =
                          total > 0 ? (item.value / total) * 100 : 0;

                      Color getSectionColor(String label) {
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
                            return colors[entry.key % colors.length];
                        }
                      }

                      return PieChartSectionData(
                        color: getSectionColor(item.key),
                        value: item.value.toDouble(),
                        title: '${percentage.toStringAsFixed(1)}%',
                        radius: isMobile ? 45 : 60,
                        titleStyle: TextStyle(
                          fontSize: isMobile ? 10 : 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        badgeWidget: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            item.value.toString(),
                            style: TextStyle(
                              fontSize: isMobile ? 8 : 10,
                              fontWeight: FontWeight.w700,
                              color: getSectionColor(item.key),
                            ),
                          ),
                        ),
                        badgePositionPercentageOffset: isMobile ? 0.1 : 0.08,
                      );
                    }).toList(),
                centerSpaceRadius: isMobile ? 30 : 40,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
