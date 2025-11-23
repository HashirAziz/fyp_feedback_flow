import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class EnhancedLineChart extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final String xAxisLabel;
  final String yAxisLabel;
  final bool isMobile;

  const EnhancedLineChart({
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
    final spots =
        entries.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
        }).toList();

    final maxValue =
        data.values.isEmpty
            ? 10
            : data.values.reduce((a, b) => a > b ? a : b).toDouble();
    final maxY = _calculateMaxY(maxValue.toDouble());

    return Padding(
      padding: const EdgeInsets.all(8),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withValues(alpha: 0.15),
                strokeWidth: 1,
                dashArray: [4, 4],
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  final text =
                      entries[index].key.contains('NUML Bus #')
                          ? entries[index].key.replaceAll('NUML Bus #', 'Bus#')
                          : entries[index].key;
                  if (index >= 0 && index < entries.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: RotatedBox(
                        quarterTurns: isMobile ? 1 : 0,
                        child: Text(
                          text,
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 11,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
                reservedSize: isMobile ? 50 : 42,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: _calculateInterval(maxY),
                getTitlesWidget: (value, meta) {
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
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: Colors.grey.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: const Color(0xFF3B82F6),
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: Colors.white,
                    strokeWidth: 2,
                    strokeColor: const Color(0xFF3B82F6),
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF3B82F6).withValues(alpha: 0.3),
                    const Color(0xFF3B82F6).withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              shadow: Shadow(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateMaxY(double maxValue) {
    return (maxValue / 5).ceil() * 5.0 + 5;
  }

  double _calculateInterval(double maxY) {
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    if (maxY <= 50) return 10;
    return 20;
  }
}
