import 'package:attendance/models/attendance_record.dart';
import 'package:attendance/models/subject.dart';
import 'package:attendance/providers/attendance_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  final Subject subject;

  const AttendanceHistoryScreen({super.key, required this.subject});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Load attendance records for this subject
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false)
          .loadAttendanceForSubject(widget.subject.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
      ),
      body: Consumer<AttendanceProvider>(
        builder: (context, attendanceProvider, child) {
          final isLoading = attendanceProvider.isLoading;
          final attendanceRecords =
              attendanceProvider.getRecordsForSubject(widget.subject.id!);

          if (isLoading && attendanceRecords.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (attendanceRecords.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.history,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No attendance records',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.0),
                    child: Text(
                      'You haven\'t marked any attendance for this subject yet',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          // Group records by month for better organization
          final groupedRecords = <String, List<AttendanceRecord>>{};

          for (var record in attendanceRecords) {
            final monthYear = DateFormat('MMMM yyyy').format(record.date);
            if (!groupedRecords.containsKey(monthYear)) {
              groupedRecords[monthYear] = [];
            }
            groupedRecords[monthYear]!.add(record);
          }

          // Sort keys by date (newest first)
          final sortedMonths = groupedRecords.keys.toList()
            ..sort((a, b) {
              final aDate = DateFormat('MMMM yyyy').parse(a);
              final bDate = DateFormat('MMMM yyyy').parse(b);
              return bDate.compareTo(aDate);
            });

          return ListView.builder(
            itemCount: sortedMonths.length,
            itemBuilder: (context, index) {
              final month = sortedMonths[index];
              final records = groupedRecords[month]!;

              // Sort records by date (newest first)
              records.sort((a, b) => b.date.compareTo(a.date));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      month,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: records.length,
                    itemBuilder: (context, recordIndex) {
                      final record = records[recordIndex];
                      return _buildAttendanceItem(record);
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAttendanceItem(AttendanceRecord record) {
    return Slidable(
      key: ValueKey(record.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) => _toggleAttendance(record),
            backgroundColor: record.isPresent ? Colors.red : Colors.green,
            foregroundColor: Colors.white,
            icon: record.isPresent ? Icons.close : Icons.check,
            label: record.isPresent ? 'Mark Absent' : 'Mark Present',
          ),
          SlidableAction(
            onPressed: (context) => _confirmDelete(record),
            backgroundColor: Colors.red.shade700,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              record.isPresent ? Colors.green.shade100 : Colors.red.shade100,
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
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showOptions(record),
        ),
      ),
    );
  }

  void _showOptions(AttendanceRecord record) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  record.isPresent ? Icons.close : Icons.check,
                  color: record.isPresent ? Colors.red : Colors.green,
                ),
                title: Text(
                    record.isPresent ? 'Mark as Absent' : 'Mark as Present'),
                onTap: () {
                  Navigator.pop(context);
                  _toggleAttendance(record);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Record'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(record);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleAttendance(AttendanceRecord record) async {
    final provider = Provider.of<AttendanceProvider>(context, listen: false);

    try {
      final updatedRecord = record.copyWith(
        isPresent: !record.isPresent,
      );

      await provider.updateAttendance(updatedRecord);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Attendance updated to ${updatedRecord.isPresent ? 'Present' : 'Absent'}')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Future<void> _confirmDelete(AttendanceRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attendance Record'),
        content: Text(
          'Are you sure you want to delete the attendance record for ${DateFormat('MMMM d, yyyy').format(record.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await Provider.of<AttendanceProvider>(context, listen: false)
            .deleteAttendance(record.id!, record.subjectId);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Attendance record deleted')),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }
}
