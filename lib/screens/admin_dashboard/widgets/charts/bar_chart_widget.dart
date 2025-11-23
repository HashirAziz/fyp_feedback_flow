import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SimpleBarChart extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String xAxisLabel;
  final String yAxisLabel;
  final bool isMobile;

  const SimpleBarChart({
    super.key,
    required this.data,
    required this.title,
    required this.xAxisLabel,
    required this.yAxisLabel,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxValue =
        data.values.isEmpty
            ? 10
            : data.values.reduce((a, b) => a > b ? a : b).toDouble();
    final maxY = _calculateMaxY(maxValue.toDouble());

    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: Colors.black87,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${entries[groupIndex].key}\n${entries[groupIndex].value}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(sideTitles: _getBottomTitles(entries)),
            leftTitles: AxisTitles(sideTitles: _getLeftTitles(maxY)),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withValues(alpha: 0.2),
                strokeWidth: 1,
                dashArray: [4, 4],
              );
            },
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: Colors.grey.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          barGroups: _getBarGroups(entries, maxY),
        ),
      ),
    );
  }

  SideTitles _getBottomTitles(List<MapEntry<String, int>> entries) {
    return SideTitles(
      showTitles: true,
      getTitlesWidget: (double value, TitleMeta meta) {
        final index = value.toInt();
        if (index < 0 || index >= entries.length) return const SizedBox();

        String tempText = entries[index].key;
        final text =
            tempText.contains('NUML Bus #')
                ? tempText.replaceAll('NUML Bus #', 'Bus#')
                : tempText;
        return Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: RotatedBox(
            quarterTurns: isMobile ? 1 : 0,
            child: Text(
              text,
              style: TextStyle(
                fontSize: isMobile ? 10 : 11,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
      reservedSize: isMobile ? 50 : 42,
      interval: 1,
    );
  }

  SideTitles _getLeftTitles(double maxY) {
    return SideTitles(
      showTitles: true,
      getTitlesWidget: (double value, TitleMeta meta) {
        if (value == meta.min || value == meta.max) return const SizedBox();
        return Text(
          value.toInt().toString(),
          style: TextStyle(
            fontSize: isMobile ? 10 : 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        );
      },
      reservedSize: isMobile ? 35 : 40,
      interval: _calculateInterval(maxY),
    );
  }

  List<BarChartGroupData> _getBarGroups(
    List<MapEntry<String, int>> entries,
    double maxY,
  ) {
    return entries.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;

      Color getBarColor(String label) {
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
            return colors[index % colors.length];
        }
      }

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: item.value.toDouble(),
            gradient: LinearGradient(
              colors: [
                getBarColor(item.key),
                getBarColor(item.key).withValues(alpha: 0.8),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: isMobile ? 14 : 18,
            borderRadius: BorderRadius.circular(6),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: maxY,
              color: Colors.grey.withValues(alpha: 0.05),
            ),
          ),
        ],
      );
    }).toList();
  }

  double _calculateMaxY(double maxValue) {
    if (maxValue == 0) return 10;
    if (maxValue < 5) return 5;
    return (maxValue / 5).ceil() * 5.0;
  }

  double _calculateInterval(double maxY) {
    if (maxY <= 5) return 1;
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    if (maxY <= 50) return 10;
    return 20;
  }
}
