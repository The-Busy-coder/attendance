import 'package:attendance/models/subject.dart';
import 'package:attendance/providers/attendance_provider.dart';
import 'package:attendance/providers/subject_provider.dart';
import 'package:attendance/screens/addsubscreen.dart';
import 'package:attendance/screens/attendancehistory.dart';
import 'package:attendance/screens/markattendance.dart';
import 'package:attendance/widgets/attendancechart.dart';
import 'package:attendance/widgets/attendancesummarycard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class SubjectScreen extends StatefulWidget {
  final Subject subject;

  const SubjectScreen({super.key, required this.subject});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  late Subject _subject;

  @override
  void initState() {
    super.initState();
    _subject = widget.subject;

    // Load attendance records for this subject
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .loadAttendanceForSubject(_subject.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_subject.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEditSubject(),
          ),
        ],
      ),
      body: Consumer2<SubjectProvider, AttendanceProvider>(
        builder: (context, subjectProvider, attendanceProvider, child) {
          // Refresh local subject data if it was updated elsewhere
          final updatedSubject = subjectProvider.subjects
              .firstWhere((s) => s.id == _subject.id, orElse: () => _subject);

          if (updatedSubject.id == _subject.id &&
              (updatedSubject.name != _subject.name ||
                  updatedSubject.totalClasses != _subject.totalClasses ||
                  updatedSubject.attendedClasses != _subject.attendedClasses)) {
            _subject = updatedSubject;
          }

          final isLoading = attendanceProvider.isLoading;
          final attendanceRecords =
              attendanceProvider.getRecordsForSubject(_subject.id!);

          return RefreshIndicator(
            onRefresh: () async {
              await attendanceProvider.refreshAttendance(_subject.id!);
              await subjectProvider.refreshSubjects();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Summary card
                AttendanceSummaryCard(
                  title: 'Attendance Overview',
                  attendedClasses: _subject.attendedClasses,
                  totalClasses: _subject.totalClasses,
                  percentage: _subject.attendancePercentage,
                ),

                const SizedBox(height: 24),

                // Attendance chart
                if (_subject.totalClasses > 0) ...[
                  const Text(
                    'Attendance Visualization',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 255,
                    child: AttendanceChart(
                      attendedClasses: _subject.attendedClasses,
                      absentClasses:
                          _subject.totalClasses - _subject.attendedClasses,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _navigateToMarkAttendance(),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Mark Attendance'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _navigateToAttendanceHistory(),
                        icon: const Icon(Icons.history),
                        label: const Text('View History'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Recent attendance
                const Text(
                  'Recent Attendance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                if (isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (attendanceRecords.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No attendance records yet. Tap "Mark Attendance" to get started.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: attendanceRecords.length < 5
                        ? attendanceRecords.length
                        : 5,
                    itemBuilder: (context, index) {
                      final record = attendanceRecords[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: record.isPresent
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            record.isPresent ? Icons.check : Icons.close,
                            color: record.isPresent ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(
                          DateFormat('EEEE, MMMM d, yyyy').format(record.date),
                        ),
                        subtitle: Text(
                          record.isPresent ? 'Present' : 'Absent',
                          style: TextStyle(
                            color: record.isPresent ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),

                if (attendanceRecords.isNotEmpty &&
                    attendanceRecords.length > 5)
                  TextButton(
                    onPressed: () => _navigateToAttendanceHistory(),
                    child: const Text('See all records'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _navigateToEditSubject() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddSubjectScreen(subject: _subject),
      ),
    );

    // Refresh data after editing
    if (mounted) {
      Provider.of<SubjectProvider>(context, listen: false).refreshSubjects();
    }
  }

  void _navigateToMarkAttendance() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MarkAttendanceScreen(subject: _subject),
      ),
    );

    // Refresh data after marking attendance
    if (mounted) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .refreshAttendance(_subject.id!);
      Provider.of<SubjectProvider>(context, listen: false).refreshSubjects();
    }
  }

  void _navigateToAttendanceHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AttendanceHistoryScreen(subject: _subject),
      ),
    );

    // Refresh data after possibly editing attendance history
    if (mounted) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .refreshAttendance(_subject.id!);
      Provider.of<SubjectProvider>(context, listen: false).refreshSubjects();
    }
  }
}
