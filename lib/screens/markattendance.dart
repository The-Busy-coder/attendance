import 'package:attendance/models/subject.dart';
import 'package:attendance/providers/attendance_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class MarkAttendanceScreen extends StatefulWidget {
  final Subject subject;

  const MarkAttendanceScreen({
    super.key,
    required this.subject,
  });

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isPresent = true;
  bool _isLoading = false;
  Map<DateTime, bool> _existingAttendance = {};

  @override
  void initState() {
    super.initState();
    // Load attendance data to check for existing records
    _loadExistingAttendance();
  }

  Future<void> _loadExistingAttendance() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final attendanceMap =
          await Provider.of<AttendanceProvider>(context, listen: false)
              .getAttendanceMapForSubject(widget.subject.id!);

      setState(() {
        _existingAttendance = attendanceMap;

        // Check if there's an existing record for today
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);

        for (final date in attendanceMap.keys) {
          final recordDate = DateTime(date.year, date.month, date.day);
          if (recordDate.isAtSameMomentAs(todayDate)) {
            _isPresent = attendanceMap[date]!;
            break;
          }
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading existing attendance: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Theme.of(context).primaryColor,
              ),
            ),
            child: child!,
          );
        });

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;

        // Check if there's an existing record for the selected date
        _checkExistingAttendance();
      });
    }
  }

  void _checkExistingAttendance() {
    final selectedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );

    bool found = false;
    for (final date in _existingAttendance.keys) {
      final recordDate = DateTime(date.year, date.month, date.day);
      if (recordDate.isAtSameMomentAs(selectedDateTime)) {
        setState(() {
          _isPresent = _existingAttendance[date]!;
        });
        found = true;
        break;
      }
    }

    if (!found) {
      setState(() {
        _isPresent = true; // Reset to default
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final isToday = _selectedDate.year == today.year &&
        _selectedDate.month == today.month &&
        _selectedDate.day == today.day;

    final dateString = isToday
        ? 'Today'
        : DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate);

    final selectedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );

    bool hasExistingRecord = false;
    for (final date in _existingAttendance.keys) {
      final recordDate = DateTime(date.year, date.month, date.day);
      if (recordDate.isAtSameMomentAs(selectedDateTime)) {
        hasExistingRecord = true;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.subject.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.subject.code,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Select Date',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateString,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Attendance Status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isPresent = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 24,
                            ),
                            decoration: BoxDecoration(
                              color: _isPresent
                                  ? Colors.green.shade50
                                  : Colors.grey.shade50,
                              border: Border.all(
                                color: _isPresent
                                    ? Colors.green
                                    : Colors.grey.shade300,
                                width: _isPresent ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: _isPresent
                                      ? Colors.green
                                      : Colors.grey.shade400,
                                  size: 40,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Present',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isPresent = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 24,
                            ),
                            decoration: BoxDecoration(
                              color: !_isPresent
                                  ? Colors.red.shade50
                                  : Colors.grey.shade50,
                              border: Border.all(
                                color: !_isPresent
                                    ? Colors.red
                                    : Colors.grey.shade300,
                                width: !_isPresent ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.cancel,
                                  color: !_isPresent
                                      ? Colors.red
                                      : Colors.grey.shade400,
                                  size: 40,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Absent',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (hasExistingRecord)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'Attendance record already exists for this date. Saving will update it.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveAttendance,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Text(
                          hasExistingRecord
                              ? 'Update Attendance'
                              : 'Save Attendance',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _saveAttendance() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Provider.of<AttendanceProvider>(context, listen: false)
          .markAttendance(widget.subject.id!, _selectedDate, _isPresent);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Attendance ${_existingAttendance.containsKey(_selectedDate) ? 'updated' : 'saved'} successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
