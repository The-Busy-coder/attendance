import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AttendanceChart extends StatelessWidget {
  final int attendedClasses;
  final int absentClasses;

  const AttendanceChart({
    super.key,
    required this.attendedClasses,
    required this.absentClasses,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              // Pie Chart
              Expanded(
                flex: 3,
                child: _buildPieChart(context),
              ),

              // Legend
              Expanded(
                flex: 2,
                child: _buildLegend(context),
              ),
            ],
          ),
        ),

        // Bar Chart
        const SizedBox(height: 20),
        SizedBox(
          height: 100,
          child: _buildBarChart(context),
        ),
      ],
    );
  }

  Widget _buildPieChart(BuildContext context) {
    final total = attendedClasses + absentClasses;
    final attendancePercentage =
        total > 0 ? (attendedClasses / total * 100).toStringAsFixed(1) : '0';

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: 0,
            centerSpaceRadius: 40,
            sections: [
              PieChartSectionData(
                value: attendedClasses.toDouble(),
                title: '',
                color: Colors.green,
                radius: 50,
              ),
              PieChartSectionData(
                value: absentClasses.toDouble(),
                title: '',
                color: Colors.red,
                radius: 50,
              ),
            ],
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$attendancePercentage%',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Attendance',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLegendItem('Present', attendedClasses, Colors.green),
        const SizedBox(height: 16),
        _buildLegendItem('Absent', absentClasses, Colors.red),
      ],
    );
  }

  Widget _buildLegendItem(String label, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('$count classes'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(BuildContext context) {
    final total = attendedClasses + absentClasses;
    final attendancePercentage =
        total > 0 ? attendedClasses / total * 100 : 0.0;

    return Column(
      children: [
        const Text(
          'Attendance Rate',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.center,
              maxY: 100,
              minY: 0,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(
                show: true,
                topTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: false,
                  ),
                ),
              ),
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [
                    BarChartRodData(
                      toY: attendancePercentage,
                      color: _getColorForAttendance(attendancePercentage),
                      width: 30,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                        topRight: Radius.circular(6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Text(
          '${attendancePercentage.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getColorForAttendance(double percentage) {
    if (percentage >= 75) return Colors.green;
    if (percentage >= 60) return Colors.amber;
    return Colors.red;
  }
}
