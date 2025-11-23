import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class HealthMetricChart extends StatelessWidget {
  final String title;
  final List<FlSpot> spots;
  final Color color;
  final String yAxisLabel;
  final double? maxY;
  final bool showGrid;

  const HealthMetricChart({
    super.key,
    required this.title,
    required this.spots,
    required this.color,
    this.yAxisLabel = '',
    this.maxY,
    this.showGrid = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: showGrid,
                    drawVerticalLine: showGrid,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.grey[200],
                      strokeWidth: 1,
                    ),
                    getDrawingVerticalLine: (value) => FlLine(
                      color: Colors.grey[200],
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: _calculateInterval(spots.length),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt() + 1}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: _calculateYInterval(),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: spots.length <= 7, // Only show dots for small datasets
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(red: (color.r * 255.0).toDouble(), green: (color.g * 255.0).toDouble(), blue: (color.b * 255.0).toDouble(), alpha: 0.1),
                      ),
                    ),
                  ],
                  minX: 0,
                  maxX: spots.isNotEmpty ? spots.last.x : 0,
                  minY: 0,
                  maxY: maxY ?? (spots.isNotEmpty ? _calculateMaxY() * 1.2 : 100),
                ),
              ),
            ),
            if (yAxisLabel.isNotEmpty) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  yAxisLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double _calculateInterval(int dataPoints) {
    if (dataPoints <= 7) return 1;
    if (dataPoints <= 14) return 2;
    if (dataPoints <= 30) return 5;
    return 7;
  }

  double _calculateYInterval() {
    final max = maxY ?? _calculateMaxY();
    if (max <= 10) return 1;
    if (max <= 50) return 5;
    if (max <= 100) return 10;
    if (max <= 200) return 20;
    if (max <= 500) return 50;
    return 100;
  }

  double _calculateMaxY() {
    if (spots.isEmpty) return 100;
    return spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) * 1.1;
  }
}
