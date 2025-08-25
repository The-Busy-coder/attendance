import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class AttendanceSummaryCard extends StatelessWidget {
  final String title;
  final int attendedClasses;
  final int totalClasses;
  final double percentage;

  const AttendanceSummaryCard({
    super.key,
    required this.title,
    required this.attendedClasses,
    required this.totalClasses,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final attendanceStatus = _getAttendanceStatus();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    attendanceStatus,
                    style: TextStyle(
                      color: _getStatusColor(),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearPercentIndicator(
              lineHeight: 12,
              percent: totalClasses > 0 ? percentage / 100 : 0,
              backgroundColor: Colors.grey.shade200,
              progressColor: _getStatusColor(),
              barRadius: const Radius.circular(8),
              animation: true,
              animationDuration: 800,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$attendedClasses/$totalClasses',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Classes Attended',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Attendance Rate',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getAttendanceStatus() {
    if (totalClasses == 0) return 'No Classes';
    if (percentage >= 75) return 'Good Standing';
    if (percentage >= 60) return 'Need Improvement';
    return "Bro it's time to get serious";
  }

  Color _getStatusColor() {
    if (totalClasses == 0) return Colors.grey;
    if (percentage >= 75) return Colors.green;
    if (percentage >= 60) return Colors.amber;
    return Colors.red;
  }
}
